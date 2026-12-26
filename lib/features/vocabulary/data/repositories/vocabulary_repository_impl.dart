import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/mappers/term_mapper.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

@LazySingleton(as: VocabularyRepository)
class VocabularyRepositoryImpl implements VocabularyRepository {
  new({
    required this.vocabularyRemoteDatasource,
    required this.vocabularyLocalDataSource,
  });

  final VocabularyRemoteDatasource vocabularyRemoteDatasource;
  final VocabularyLocalDataSource vocabularyLocalDataSource;
  VocabularyRemoteDatasource get _vocabularyRemoteDatasource =>
      vocabularyRemoteDatasource;
  VocabularyLocalDataSource get _vocabularyLocalDataSource =>
      vocabularyLocalDataSource;

  SaveTermRequest _toSaveTermRequest({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  }) => SaveTermRequest(
    termWord: termWord,
    sourceLanguage: TranslationLanguage.values.firstWhere(
      (language) => language.backendValue == sourceLanguage,
      orElse: () => TranslationLanguage.english,
    ),
    targetLanguage: TranslationLanguage.values.firstWhere(
      (language) => language.backendValue == targetLanguage,
      orElse: () => TranslationLanguage.arabic,
    ),
    termDefinitions: definitions,
    exampleSentence: exampleSentence.trim().isEmpty
        ? null
        : exampleSentence.trim(),
    exampleDefinition: exampleDefinition.trim().isEmpty
        ? null
        : exampleDefinition.trim(),
  );

  @override
  Future<Either<AppFailure, TermEntity>> confirmTermSave({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  }) => captureAppResult(() async {
    final request = _toSaveTermRequest(
      termWord: termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      definitions: definitions,
      exampleSentence: exampleSentence,
      exampleDefinition: exampleDefinition,
    );
    final res = await _vocabularyRemoteDatasource.confirmTermSave(request);
    if (res.data != null) {
      return TermMapper.toEntity(res.data!);
    }
    throw AppException(res.message, statusCode: res.statusCode);
  }, fallback: 'Failed to save the term. Please try again.');

  @override
  Future<Either<AppFailure, TermEntity?>> findSyncedTerm({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    final result = await captureAppResult<TermEntity?>(() async {
      final response = await _vocabularyRemoteDatasource.findTermByKey(
        termWord,
        sourceLanguage,
        targetLanguage,
      );
      return response.data != null ? TermMapper.toEntity(response.data!) : null;
    }, fallback: 'Failed to find the synced term. Please try again.');
    return await result.match(
      (failure) => failure.statusCode == 404
          ? const Right<AppFailure, TermEntity?>(null)
          : Left<AppFailure, TermEntity?>(failure),
      Right<AppFailure, TermEntity?>.new,
    );
  }

  @override
  Future<Either<AppFailure, TermEntity>> updateSyncedTerm({
    required int id,
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  }) => captureAppResult(() async {
    final request = _toSaveTermRequest(
      termWord: termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      definitions: definitions,
      exampleSentence: exampleSentence,
      exampleDefinition: exampleDefinition,
    );
    final response = await _vocabularyRemoteDatasource.updateTermById(
      id,
      request,
    );
    if (response.data != null) {
      return TermMapper.toEntity(response.data!);
    }
    throw AppException(response.message, statusCode: response.statusCode);
  }, fallback: 'Failed to update the synced term. Please try again.');

  @override
  Future<Either<AppFailure, Unit>> deleteTermById(int id) =>
      captureAppResult(() async {
        await _vocabularyRemoteDatasource.deleteTermById(id);
        return unit;
      }, fallback: 'Failed to delete the term. Please try again.');

  @override
  Future<Either<AppFailure, List<TermEntity>>> getAllTerms() =>
      captureAppResult(() async {
        final res = await _vocabularyRemoteDatasource.getAllTerms();
        final terms = res.data == null ? null : parseVocabularyTerms(res.data);
        return terms?.map(TermMapper.toEntity).toList() ?? const [];
      }, fallback: 'Failed to retrieve all terms. Please try again.');

  @override
  Future<Either<AppFailure, TermEntity>> getTermById(int id) =>
      captureAppResult(() async {
        final res = await _vocabularyRemoteDatasource.getTermById(id);
        if (res.data != null) {
          return TermMapper.toEntity(res.data!);
        }
        throw AppException(res.message, statusCode: res.statusCode);
      }, fallback: 'Failed to retrieve term by id. Please try again.');

  @override
  Future<Either<AppFailure, Unit>> updateLocalTerm(TermEntity term) =>
      captureAppResult(() async {
        await _vocabularyLocalDataSource.updateTerm(TermMapper.toModel(term));
        return unit;
      });

  @override
  Future<Either<AppFailure, Unit>> updateLocalTermInFolder(
    TermEntity term, {
    required int folderId,
  }) => captureAppResult(() async {
    await _vocabularyLocalDataSource.updateTermInFolder(
      TermMapper.toModel(term),
      folderId: folderId,
    );
    return unit;
  });

  @override
  Future<Either<AppFailure, Unit>> updateLocalTerms(List<TermEntity> terms) =>
      captureAppResult(() async {
        await _vocabularyLocalDataSource.updateTerms(
          terms.map(TermMapper.toModel).toList(),
        );
        return unit;
      });

  @override
  Future<Either<AppFailure, Unit>> resetLocalTermCloudStatus(int id) =>
      captureAppResult(() async {
        await _vocabularyLocalDataSource.resetTermCloudStatus(id);
        return unit;
      });

  @override
  Future<Either<AppFailure, List<TermEntity>>> getLocalRecentTerms({
    int limit = 5,
  }) => captureAppResult(() async {
    final terms = await _vocabularyLocalDataSource.getRecentTerms(limit: limit);
    return terms.map(TermMapper.toEntity).toList();
  });

  @override
  Future<Either<AppFailure, TermEntity?>> getLocalWordOfTheDay() =>
      captureAppResult(() async {
        final term = await _vocabularyLocalDataSource.getWordOfTheDay();
        return term != null ? TermMapper.toEntity(term) : null;
      });

  @override
  Future<Either<AppFailure, List<TermEntity>>> getLocalTerms() =>
      captureAppResult(() async {
        final terms = await _vocabularyLocalDataSource.getAllTerms();
        return terms.map(TermMapper.toEntity).toList();
      });

  @override
  Future<Either<AppFailure, Unit>> deleteLocalTerm(TermEntity term) =>
      captureAppResult(() async {
        await _vocabularyLocalDataSource.deleteTerm(TermMapper.toModel(term));
        return unit;
      });
}
