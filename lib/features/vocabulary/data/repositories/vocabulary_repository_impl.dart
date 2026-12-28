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

  String _buildTermKey(
    String word,
    String? sourceLanguage,
    String? targetLanguage,
  ) {
    return '${word.trim().toLowerCase()}_${sourceLanguage?.trim().toLowerCase() ?? ''}_${targetLanguage?.trim().toLowerCase() ?? ''}';
  }

  @override
  Future<Either<AppFailure, Unit>> deleteTermById(int id) =>
      captureAppResult(() async {
        await _vocabularyRemoteDatasource.deleteTermById(id);
        return unit;
      }, fallback: 'Failed to delete the term. Please try again.');

  @override
  Future<Either<AppFailure, List<TermEntity>>> getAllTerms() =>
      captureAppResult(() async {
        var localTerms = <TermEntity>[];
        try {
          localTerms = (await _vocabularyLocalDataSource.getAllTerms())
              .map(TermMapper.toEntity)
              .toList();
        } on Object catch (_) {}

        final allServerTerms = <TermEntity>[];
        var page = 0;
        var totalPages = 1;
        do {
          final res = await _vocabularyRemoteDatasource.getAllTerms(page, 100);
          final data = res.data;
          if (data == null) {
            throw AppException(res.message, statusCode: res.statusCode);
          }
          allServerTerms.addAll(
            parseVocabularyTerms(data).map(TermMapper.toEntity),
          );
          totalPages = data is Map ? data['totalPages'] as int? ?? 1 : 1;
        } while (++page < totalPages);

        final onlineKeys = allServerTerms
            .map(
              (term) => _buildTermKey(
                term.termWord,
                term.sourceLanguage,
                term.targetLanguage,
              ),
            )
            .toSet();

        final localTermsWithCloudStatus = <TermEntity>[];
        for (final term in localTerms) {
          final key = _buildTermKey(
            term.termWord,
            term.sourceLanguage,
            term.targetLanguage,
          );
          if (term.id > 0 && !onlineKeys.contains(key)) {
            await _vocabularyLocalDataSource.resetTermCloudStatus(term.id);
            localTermsWithCloudStatus.add(
              TermEntity(
                id: 0,
                termWord: term.termWord,
                sourceLanguage: term.sourceLanguage,
                targetLanguage: term.targetLanguage,
                definitions: term.definitions,
                examples: term.examples,
                exampleDefinitions: term.exampleDefinitions,
              ),
            );
          } else {
            localTermsWithCloudStatus.add(term);
          }
        }

        final combined = [
          ...allServerTerms,
          ...localTermsWithCloudStatus.where((term) {
            final key = _buildTermKey(
              term.termWord,
              term.sourceLanguage,
              term.targetLanguage,
            );
            return term.id <= 0 || !onlineKeys.contains(key);
          }),
        ];

        await _vocabularyLocalDataSource.updateTerms(
          allServerTerms.map(TermMapper.toModel).toList(),
        );

        return combined;
      }, fallback: 'Failed to retrieve all terms. Please try again.');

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
