import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

class VocabularyRepositoryImpl implements VocabularyRepository {
  new({
    required this._vocabularyRemoteDatasource,
    VocabularyLocalDataSource? vocabularyLocalDataSource,
  }) : _vocabularyLocalDataSource =
           vocabularyLocalDataSource ?? VocabularyLocalDataSourceImpl();

  final VocabularyRemoteDatasource _vocabularyRemoteDatasource;
  final VocabularyLocalDataSource _vocabularyLocalDataSource;

  TermEntity _mapTermToEntity(Term t) => TermEntity(
    id: t.id,
    termWord: t.termWord,
    sourceLanguage: t.sourceLanguage,
    targetLanguage: t.targetLanguage,
    definitions: t.termDefinitions.map((d) => d.definition).toSet(),
    examples: t.termExamples.map((e) => e.exampleSentence).toSet(),
    exampleDefinitions: t.exampleDefinitions
        .map((ed) => ed.exampleDefinition)
        .toSet(),
  );

  Term _mapEntityToTerm(TermEntity e) => Term(
    id: e.id,
    termWord: e.termWord,
    sourceLanguage: e.sourceLanguage,
    targetLanguage: e.targetLanguage,
    termDefinitions: e.definitions
        .map((d) => TermDefinition(id: 0, definition: d))
        .toSet(),
    termExamples: e.examples
        .map((ex) => Example(id: 0, exampleSentence: ex))
        .toSet(),
    exampleDefinitions: e.exampleDefinitions
        .map((ed) => ExampleDefinition(id: 0, exampleDefinition: ed))
        .toSet(),
  );

  @override
  Future<ApiResponse<TermEntity>> confirmTermSave({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  }) async {
    try {
      final request = SaveTermRequest(
        termWord: termWord,
        sourceLanguage: TranslationLanguage.values.firstWhere(
          (l) => l.backendValue == sourceLanguage,
          orElse: () => TranslationLanguage.english,
        ),
        targetLanguage: TranslationLanguage.values.firstWhere(
          (l) => l.backendValue == targetLanguage,
          orElse: () => TranslationLanguage.arabic,
        ),
        termDefinitions: definitions,
        exampleSentence: exampleSentence,
        exampleDefinition: exampleDefinition,
      );
      final res = await _vocabularyRemoteDatasource.confirmTermSave(request);
      return ApiResponse<TermEntity>(
        statusCode: res.statusCode,
        message: res.message,
        data: res.data != null ? _mapTermToEntity(res.data!) : null,
      );
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to save the term. Please try again.',
      );
    }
  }

  @override
  Future<ApiResponse<void>> deleteTermById(int id) async {
    try {
      return await _vocabularyRemoteDatasource.deleteTermById(id);
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to delete the term. Please try again.',
      );
    }
  }

  @override
  Future<ApiResponse<List<TermEntity>>> getAllTerms() async {
    try {
      final res = await _vocabularyRemoteDatasource.getAllTerms();
      return ApiResponse<List<TermEntity>>(
        statusCode: res.statusCode,
        message: res.message,
        data: res.data?.map(_mapTermToEntity).toList(),
      );
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to retrieve all terms. Please try again.',
      );
    }
  }

  @override
  Future<ApiResponse<TermEntity>> getTermById(int id) async {
    try {
      final res = await _vocabularyRemoteDatasource.getTermById(id);
      return ApiResponse<TermEntity>(
        statusCode: res.statusCode,
        message: res.message,
        data: res.data != null ? _mapTermToEntity(res.data!) : null,
      );
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to retrieve term by id. Please try again.',
      );
    }
  }

  @override
  Future<void> updateLocalTerm(TermEntity term) async {
    await _vocabularyLocalDataSource.updateTerm(_mapEntityToTerm(term));
  }

  @override
  Future<void> updateLocalTerms(List<TermEntity> terms) async {
    await _vocabularyLocalDataSource.updateTerms(
      terms.map(_mapEntityToTerm).toList(),
    );
  }

  @override
  Future<void> resetLocalTermCloudStatus(int id) async {
    await _vocabularyLocalDataSource.resetTermCloudStatus(id);
  }

  @override
  Future<List<TermEntity>> getLocalRecentTerms({int limit = 5}) async {
    final terms = await _vocabularyLocalDataSource.getRecentTerms(limit: limit);
    return terms.map(_mapTermToEntity).toList();
  }

  @override
  Future<TermEntity?> getLocalWordOfTheDay() async {
    final term = await _vocabularyLocalDataSource.getWordOfTheDay();
    return term != null ? _mapTermToEntity(term) : null;
  }

  @override
  Future<List<TermEntity>> getLocalTerms() async {
    final terms = await _vocabularyLocalDataSource.getAllTerms();
    return terms.map(_mapTermToEntity).toList();
  }

  @override
  Future<void> deleteLocalTerm(TermEntity term) async {
    await _vocabularyLocalDataSource.deleteTerm(_mapEntityToTerm(term));
  }
}
