import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:smart_translator_test/features/vocabulary/domain/usecases/sync_term_use_case.dart';

import '../support/either_test_helpers.dart';

class _MockVocabularyRepository extends Mock implements VocabularyRepository;

class _FakeTermEntity extends Fake implements TermEntity;

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeTermEntity());
  });

  late _MockVocabularyRepository repository;
  late SyncTermUseCase useCase;

  const localTerm = TermEntity(
    id: 0,
    termWord: 'hello',
    sourceLanguage: 'ENGLISH',
    targetLanguage: 'ARABIC',
    definitions: {'local meaning'},
    examples: {},
    exampleDefinitions: {},
  );
  const syncedTerm = TermEntity(
    id: 41,
    termWord: 'hello',
    sourceLanguage: 'ENGLISH',
    targetLanguage: 'ARABIC',
    definitions: {'server meaning'},
    examples: {},
    exampleDefinitions: {},
  );

  setUp(() {
    repository = _MockVocabularyRepository();
    useCase = SyncTermUseCase(repository);
  });

  test(
    'recovers a duplicate conflict by retrieving and caching the server term',
    () async {
      when(
        () => repository.confirmTermSave(
          termWord: 'hello',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          definitions: {'local meaning'},
          exampleSentence: '',
          exampleDefinition: '',
        ),
      ).thenAnswer((_) async => left('Term already exists', statusCode: 409));
      when(
        () => repository.findSyncedTerm(
          termWord: 'hello',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
        ),
      ).thenAnswer((_) async => right(syncedTerm));
      when(() => repository.updateLocalTerm(syncedTerm))
          .thenAnswer((_) async => rightUnit());

      final result = await useCase.execute(localTerm);

      expect(result.getRight().toNullable(), syncedTerm);
      verify(
        () => repository.findSyncedTerm(
          termWord: 'hello',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
        ),
      ).called(1);
      verify(() => repository.updateLocalTerm(syncedTerm)).called(1);
    },
  );
}
