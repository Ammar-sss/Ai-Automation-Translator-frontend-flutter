import 'package:fpdart/fpdart.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';

import '../entities/term_entity.dart';

abstract class VocabularyRepository {
  Future<Either<AppFailure, TermEntity>> confirmTermSave({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  });
  Future<Either<AppFailure, TermEntity?>> findSyncedTerm({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
  });
  Future<Either<AppFailure, TermEntity>> updateSyncedTerm({
    required int id,
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    required Set<String> definitions,
    required String exampleSentence,
    required String exampleDefinition,
  });
  Future<Either<AppFailure, TermEntity>> getTermById(int id);
  Future<Either<AppFailure, List<TermEntity>>> getAllTerms();
  Future<Either<AppFailure, Unit>> deleteTermById(int id);
  Future<Either<AppFailure, Unit>> updateLocalTerm(TermEntity term);
  Future<Either<AppFailure, Unit>> updateLocalTermInFolder(
    TermEntity term, {
    required int folderId,
  });
  Future<Either<AppFailure, Unit>> updateLocalTerms(List<TermEntity> terms);
  Future<Either<AppFailure, Unit>> resetLocalTermCloudStatus(int id);
  Future<Either<AppFailure, List<TermEntity>>> getLocalRecentTerms({
    int limit = 5,
  });
  Future<Either<AppFailure, TermEntity?>> getLocalWordOfTheDay();
  Future<Either<AppFailure, List<TermEntity>>> getLocalTerms();
  Future<Either<AppFailure, Unit>> deleteLocalTerm(TermEntity term);
}
