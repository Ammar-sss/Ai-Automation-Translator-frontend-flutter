import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

class VocabularyRepositoryImpl implements VocabularyRepository {
  final VocabularyRemoteDatasource _vocabularyRemoteDatasource;
  final VocabularyLocalDataSource _vocabularyLocalDataSource;

  VocabularyRepositoryImpl({
    required this._vocabularyRemoteDatasource,
    VocabularyLocalDataSource? vocabularyLocalDataSource,
  }) : _vocabularyLocalDataSource =
           vocabularyLocalDataSource ?? VocabularyLocalDataSourceImpl();

  @override
  Future<ApiResponse<Term>> confirmTermSave(
    SaveTermRequest saveTermRequest,
  ) async {
    try {
      return await _vocabularyRemoteDatasource.confirmTermSave(saveTermRequest);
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
  Future<ApiResponse<List<Term>>> getAllTerms() async {
    try {
      return await _vocabularyRemoteDatasource.getAllTerms();
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to retrieve all terms. Please try again.',
      );
    }
  }

  @override
  Future<ApiResponse<Term>> getTermById(int id) async {
    try {
      return await _vocabularyRemoteDatasource.getTermById(id);
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to retrieve term by id. Please try again.',
      );
    }
  }

  @override
  Future<void> updateLocalTerm(Term term) async {
    await _vocabularyLocalDataSource.updateTerm(term);
  }

  @override
  Future<void> updateLocalTerms(List<Term> terms) async {
    await _vocabularyLocalDataSource.updateTerms(terms);
  }

  @override
  Future<void> resetLocalTermCloudStatus(int id) async {
    await _vocabularyLocalDataSource.resetTermCloudStatus(id);
  }

  @override
  Future<List<Term>> getLocalRecentTerms({int limit = 5}) async {
    return await _vocabularyLocalDataSource.getRecentTerms(limit: limit);
  }

  @override
  Future<Term?> getLocalWordOfTheDay() async {
    return await _vocabularyLocalDataSource.getWordOfTheDay();
  }

  @override
  Future<List<Term>> getLocalTerms() async {
    return await _vocabularyLocalDataSource.getAllTerms();
  }
}
