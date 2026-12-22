import '../../../../core/util/api_response.dart';
import '../entities/term_entity.dart';

abstract class VocabularyRepository {
  Future<ApiResponse<TermEntity>> confirmTermSave({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  });
  Future<TermEntity?> findSyncedTerm({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
  });
  Future<ApiResponse<TermEntity>> updateSyncedTerm({
    required int id,
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  });
  Future<ApiResponse<TermEntity>> getTermById(int id);
  Future<ApiResponse<List<TermEntity>>> getAllTerms();
  Future<ApiResponse<void>> deleteTermById(int id);
  Future<void> updateLocalTerm(TermEntity term);
  Future<void> updateLocalTermInFolder(
    TermEntity term, {
    required int folderId,
  });
  Future<void> updateLocalTerms(List<TermEntity> terms);
  Future<void> resetLocalTermCloudStatus(int id);
  Future<List<TermEntity>> getLocalRecentTerms({int limit = 5});
  Future<TermEntity?> getLocalWordOfTheDay();
  Future<List<TermEntity>> getLocalTerms();
  Future<void> deleteLocalTerm(TermEntity term);
}
