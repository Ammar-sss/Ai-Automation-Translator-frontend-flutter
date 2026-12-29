// Constructor syntax declaration.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

@injectable
class SyncTermUseCase {
  const SyncTermUseCase(this.repository);

  final VocabularyRepository repository;

  Future<Either<AppFailure, TermEntity>> execute(TermEntity term) async {
    final syncResult = await repository.confirmTermSave(
      termWord: term.termWord,
      sourceLanguage: term.sourceLanguage ?? 'ENGLISH',
      targetLanguage: term.targetLanguage ?? 'ARABIC',
      definitions: term.definitions,
      exampleSentence: term.examples.isNotEmpty ? term.examples.first : '',
      exampleDefinition: term.exampleDefinitions.isNotEmpty
          ? term.exampleDefinitions.first
          : '',
    );
    return await syncResult.match<Future<Either<AppFailure, TermEntity>>>((
      failure,
    ) async {
      if (failure.statusCode != 409) {
        return Left<AppFailure, TermEntity>(failure);
      }

      final duplicateResult = await repository.findSyncedTerm(
        termWord: term.termWord,
        sourceLanguage: term.sourceLanguage ?? 'ENGLISH',
        targetLanguage: term.targetLanguage ?? 'ARABIC',
      );
      return await duplicateResult.match(
        (lookupFailure) async => Left<AppFailure, TermEntity>(lookupFailure),
        (duplicate) async {
          if (duplicate == null) {
            return Left<AppFailure, TermEntity>(failure);
          }
          return await _cacheSyncedTerm(duplicate);
        },
      );
    }, _cacheSyncedTerm);
  }

  Future<Either<AppFailure, TermEntity>> _cacheSyncedTerm(
    TermEntity syncedTerm,
  ) async {
    final cacheResult = await repository.updateLocalTerm(syncedTerm);
    return await cacheResult.match(
      Left<AppFailure, TermEntity>.new,
      (_) => Right<AppFailure, TermEntity>(syncedTerm),
    );
  }
}
