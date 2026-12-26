import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

import '../support/either_test_helpers.dart';

class MockVocabularyRepository extends Mock implements VocabularyRepository;

void main() {
  setUpAll(() {
    registerFallbackValue(
      const TermEntity(
        id: 0,
        termWord: 'dummy',
        definitions: {},
        examples: {},
        exampleDefinitions: {},
      ),
    );
  });

  late MockVocabularyRepository mockRepo;
  late VocabularyCubit cubit;

  setUp(() {
    mockRepo = MockVocabularyRepository();
    when(() => mockRepo.getLocalTerms()).thenAnswer((_) async => right([]));
    cubit = VocabularyCubit(mockRepo);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('initial state is VocabularyInitial', () {
    expect(cubit.state, isA<VocabularyInitial>());
  });

  group('getAllTerms', () {
    final termEntities = <TermEntity>[
      const TermEntity(
        id: 1,
        termWord: 'apple',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {},
        examples: {},
        exampleDefinitions: {},
      ),
      const TermEntity(
        id: 2,
        termWord: 'book',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {},
        examples: {},
        exampleDefinitions: {},
      ),
    ];

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoaded (loading), VocabularyLoaded (success)] on success',
      build: () {
        when(() => mockRepo.getAllTerms())
            .thenAnswer((_) async => right(termEntities));
        when(() => mockRepo.updateLocalTerms(any()))
            .thenAnswer((_) async => rightUnit());
        return cubit;
      },
      act: (c) => c.getAllTerms(),
      expect: () => [
        isA<VocabularyLoaded>().having((s) => s.isLoading, 'isLoading', true),
        isA<VocabularyLoaded>().having((s) => s.terms.length, 'length', 2),
      ],
    );

    test(
      'coalesces concurrent fetches and caches an empty successful result',
      () async {
        final response = Completer<Either<AppFailure, List<TermEntity>>>();
        when(() => mockRepo.getAllTerms()).thenAnswer((_) => response.future);
        when(() => mockRepo.updateLocalTerms(any()))
            .thenAnswer((_) async => rightUnit());

        final firstRequest = cubit.getAllTerms();
        final secondRequest = cubit.getAllTerms();
        response.complete(right(const []));

        await Future.wait([firstRequest, secondRequest]);
        await cubit.getAllTerms();

        verify(() => mockRepo.getAllTerms()).called(1);
        expect(cubit.cachedTerms, isEmpty);
      },
    );

    test('fetches the full list after an individual term was saved', () async {
      const savedTerm = TermEntity(
        id: 8,
        termWord: 'saved',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {},
        examples: {},
        exampleDefinitions: {},
      );
      const request = TermEntity(
        id: 0,
        termWord: 'saved',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'definition'},
        examples: {'Example'},
        exampleDefinitions: {'Translation'},
      );
      when(
        () => mockRepo.confirmTermSave(
          termWord: any(named: 'termWord'),
          sourceLanguage: any(named: 'sourceLanguage'),
          targetLanguage: any(named: 'targetLanguage'),
          definitions: any(named: 'definitions'),
          exampleSentence: any(named: 'exampleSentence'),
          exampleDefinition: any(named: 'exampleDefinition'),
        ),
      ).thenAnswer((_) async => right(savedTerm));
      when(() => mockRepo.updateLocalTerm(any()))
          .thenAnswer((_) async => rightUnit());
      when(() => mockRepo.getAllTerms())
          .thenAnswer((_) async => right(const []));
      when(() => mockRepo.updateLocalTerms(any()))
          .thenAnswer((_) async => rightUnit());

      await cubit.confirmTermSave(request);
      await cubit.getAllTerms();

      verify(() => mockRepo.getAllTerms()).called(1);
    });

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoaded (loading), VocabularyLoaded (error)] on error',
      build: () {
        when(() => mockRepo.getAllTerms())
            .thenAnswer((_) async => left('Fetch error'));
        return cubit;
      },
      act: (c) => c.getAllTerms(),
      expect: () => [
        isA<VocabularyLoaded>().having((s) => s.isLoading, 'isLoading', true),
        isA<VocabularyLoaded>().having(
          (s) => s.message,
          'message',
          'Fetch error',
        ),
      ],
    );

    test('preserves local cloud IDs when the remote refresh fails', () async {
      const localTerm = TermEntity(
        id: 71,
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {},
        examples: {},
        exampleDefinitions: {},
      );
      when(() => mockRepo.getLocalTerms())
          .thenAnswer((_) async => right([localTerm]));
      when(() => mockRepo.getAllTerms())
          .thenAnswer((_) async => left('Invalid response'));

      await cubit.getAllTerms(force: true);

      expect(cubit.cachedTerms.single.id, 71);
      verifyNever(() => mockRepo.resetLocalTermCloudStatus(any()));
    });
  });

  group('getTermById', () {
    const termEntity = TermEntity(
      id: 1,
      termWord: 'apple',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      definitions: {},
      examples: {},
      exampleDefinitions: {},
    );

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoaded (loading), TermDetailLoaded] on success',
      build: () {
        when(() => mockRepo.getTermById(1))
            .thenAnswer((_) async => right(termEntity));
        return cubit;
      },
      act: (c) => c.getTermById(1),
      expect: () => [
        isA<VocabularyLoaded>().having((s) => s.isLoading, 'isLoading', true),
        isA<TermDetailLoaded>().having(
          (s) => s.term.termWord,
          'termWord',
          'apple',
        ),
      ],
    );
  });

  group('confirmTermSave', () {
    const request = TermEntity(
      id: 0,
      termWord: 'apple',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      definitions: {'fruit'},
      examples: {'An apple a day'},
      exampleDefinitions: {'Tuffaha'},
    );
    const savedEntity = TermEntity(
      id: 10,
      termWord: 'apple',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      definitions: {},
      examples: {},
      exampleDefinitions: {},
    );

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoaded (saving), VocabularyLoaded (success)] on success',
      build: () {
        when(
          () => mockRepo.confirmTermSave(
            termWord: any(named: 'termWord'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
            definitions: any(named: 'definitions'),
            exampleSentence: any(named: 'exampleSentence'),
            exampleDefinition: any(named: 'exampleDefinition'),
          ),
        ).thenAnswer((_) async => right(savedEntity));
        when(() => mockRepo.updateLocalTerm(any()))
            .thenAnswer((_) async => rightUnit());
        return cubit;
      },
      act: (c) => c.confirmTermSave(request),
      expect: () => [
        isA<VocabularyLoaded>().having((s) => s.isSaving, 'isSaving', true),
        isA<VocabularyLoaded>().having((s) => s.savedTerm?.id, 'id', 10),
      ],
    );

    test('keeps an unsynced domain term locally when saving fails', () async {
      const request = TermEntity(
        id: 55,
        termWord: 'apple',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'fruit'},
        examples: {' An apple a day '},
        exampleDefinitions: {' Tuffaha '},
      );
      when(
        () => mockRepo.confirmTermSave(
          termWord: any(named: 'termWord'),
          sourceLanguage: any(named: 'sourceLanguage'),
          targetLanguage: any(named: 'targetLanguage'),
          definitions: any(named: 'definitions'),
          exampleSentence: any(named: 'exampleSentence'),
          exampleDefinition: any(named: 'exampleDefinition'),
        ),
      ).thenAnswer((_) async => left('Server unavailable'));
      when(() => mockRepo.updateLocalTerm(any()))
          .thenAnswer((_) async => rightUnit());

      final saved = await cubit.confirmTermSave(request);

      expect(saved, isNotNull);
      expect(saved!.id, 0);
      expect(saved.termWord, 'apple');
      expect(saved.definitions, {'fruit'});
      expect(saved.examples, {'An apple a day'});
      expect(saved.exampleDefinitions, {'Tuffaha'});
      expect(cubit.cachedTerms.single.id, 0);
    });

    test(
      'adds the server-returned term to the synced vocabulary list',
      () async {
        when(
          () => mockRepo.confirmTermSave(
            termWord: any(named: 'termWord'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
            definitions: any(named: 'definitions'),
            exampleSentence: any(named: 'exampleSentence'),
            exampleDefinition: any(named: 'exampleDefinition'),
          ),
        ).thenAnswer((_) async => right(savedEntity));
        when(() => mockRepo.updateLocalTerm(any()))
            .thenAnswer((_) async => rightUnit());

        await cubit.confirmTermSave(request);

        expect(cubit.syncedTerms, hasLength(1));
        expect(cubit.syncedTerms.single.id, 10);
        expect(
          cubit.isTermSavedOnline(
            'apple',
            sourceLanguage: 'ENGLISH',
            targetLanguage: 'ARABIC',
          ),
          isTrue,
        );
      },
    );

    test(
      'a create conflict returns the duplicate without replacing local data',
      () async {
        const duplicate = TermEntity(
          id: 33,
          termWord: 'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          definitions: {'online definition'},
          examples: {},
          exampleDefinitions: {},
        );
        when(
          () => mockRepo.confirmTermSave(
            termWord: any(named: 'termWord'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
            definitions: any(named: 'definitions'),
            exampleSentence: any(named: 'exampleSentence'),
            exampleDefinition: any(named: 'exampleDefinition'),
          ),
        ).thenAnswer((_) async => left('Duplicate', statusCode: 409));
        when(
          () => mockRepo.findSyncedTerm(
            termWord: 'apple',
            sourceLanguage: 'ENGLISH',
            targetLanguage: 'ARABIC',
          ),
        ).thenAnswer((_) async => right(duplicate));

        final result = await cubit.confirmTermSave(request);

        expect(result, isNull);
        expect(cubit.syncedTerms.single.id, 33);
        expect(cubit.cachedTerms, isEmpty);
        verifyNever(() => mockRepo.updateLocalTerm(any()));
      },
    );
  });

  test(
    'updating a duplicate replaces synced and cached content only on success',
    () async {
      const updatedEntity = TermEntity(
        id: 33,
        termWord: 'apple',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'local replacement'},
        examples: {'An apple a day'},
        exampleDefinitions: {'Tuffaha'},
      );
      when(
        () => mockRepo.updateSyncedTerm(
          id: 33,
          termWord: 'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          definitions: {'fruit'},
          exampleSentence: 'An apple a day',
          exampleDefinition: 'Tuffaha',
        ),
      ).thenAnswer((_) async => right(updatedEntity));
      when(() => mockRepo.updateLocalTerm(any()))
          .thenAnswer((_) async => rightUnit());

      final result = await cubit.updateSyncedTerm(
        id: 33,
        term: const TermEntity(
          id: 33,
          termWord: 'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          definitions: {'fruit'},
          examples: {'An apple a day'},
          exampleDefinitions: {'Tuffaha'},
        ),
      );

      expect(result!.id, 33);
      expect(result.definitions.single, 'local replacement');
      expect(cubit.syncedTerms.single.definitions.single, 'local replacement');
      expect(cubit.cachedTerms.single.id, 33);
      verify(() => mockRepo.updateLocalTerm(any())).called(1);
    },
  );

  test(
    'deleting a synced term keeps its local copy and marks it unsynced',
    () async {
      var localTerms = <TermEntity>[
        const TermEntity(
          id: 41,
          termWord: 'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          definitions: {'fruit'},
          examples: {},
          exampleDefinitions: {},
        ),
      ];
      when(() => mockRepo.getLocalTerms())
          .thenAnswer((_) async => right(localTerms));
      when(() => mockRepo.getAllTerms())
          .thenAnswer((_) async => right(localTerms));
      when(() => mockRepo.updateLocalTerms(any()))
          .thenAnswer((_) async => rightUnit());
      when(() => mockRepo.deleteTermById(41))
          .thenAnswer((_) async => rightUnit());
      when(() => mockRepo.resetLocalTermCloudStatus(41)).thenAnswer((_) async {
        localTerms = [
          const TermEntity(
            id: 0,
            termWord: 'apple',
            sourceLanguage: 'ENGLISH',
            targetLanguage: 'ARABIC',
            definitions: {'fruit'},
            examples: {},
            exampleDefinitions: {},
          ),
        ];
        return rightUnit();
      });

      await cubit.getAllTerms(force: true);
      await cubit.deleteTermById(41);

      expect(cubit.syncedTerms, isEmpty);
      expect(cubit.state, isA<VocabularyLoaded>());
      final state = cubit.state as VocabularyLoaded;
      expect(state.terms, hasLength(1));
      expect(state.terms.single.id, 0);
      expect(
        cubit.isTermSavedOnline(
          'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
        ),
        isFalse,
      );
      verify(() => mockRepo.resetLocalTermCloudStatus(41)).called(1);
      verifyNever(() => mockRepo.deleteLocalTerm(any()));
    },
  );

  test('refuses to update when there is no positive online term ID', () async {
    const request = TermEntity(
      id: 0,
      termWord: 'apple',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      definitions: {'fruit'},
      examples: {},
      exampleDefinitions: {},
    );

    await expectLater(
      cubit.updateSyncedTerm(id: 0, term: request),
      throwsArgumentError,
    );

    verifyNever(
      () => mockRepo.updateSyncedTerm(
        id: 0,
        termWord: 'apple',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'fruit'},
        exampleSentence: '',
        exampleDefinition: '',
      ),
    );
  });

  test('matches synced Kurdish terms by their language codes', () async {
    final languageCodes = {
      'ckb': 'KURDISH_SORANI',
      'kmr': 'KURDISH_KURMANJI',
      'ku': 'KURDISH_BADINI',
    };
    when(() => mockRepo.updateLocalTerms(any()))
        .thenAnswer((_) async => rightUnit());

    for (final entry in languageCodes.entries) {
      cubit.reset();
      when(() => mockRepo.getAllTerms()).thenAnswer(
        (_) async => right([
          TermEntity(
            id: 1,
            termWord: 'hello',
            sourceLanguage: entry.value,
            targetLanguage: 'ENGLISH',
            definitions: const {},
            examples: const {},
            exampleDefinitions: const {},
          ),
        ]),
      );

      await cubit.getAllTerms(force: true);

      expect(
        cubit.getSavedOnlineTerm(
          'hello',
          sourceLanguage: entry.key,
          targetLanguage: 'en',
        ),
        isNotNull,
        reason: 'Expected ${entry.key} to match ${entry.value}',
      );
    }
  });

  test('reset clears cachedTerms and resets state to VocabularyInitial', () {
    cubit.reset();
    expect(cubit.state, isA<VocabularyInitial>());
    expect(cubit.cachedTerms, isEmpty);
    expect(cubit.syncedTerms, isEmpty);
  });

  test('reset invalidates the full-list cache', () async {
    when(() => mockRepo.getAllTerms()).thenAnswer((_) async => right(const []));
    when(() => mockRepo.updateLocalTerms(any()))
        .thenAnswer((_) async => rightUnit());

    await cubit.getAllTerms();
    cubit.reset();
    await cubit.getAllTerms();

    verify(() => mockRepo.getAllTerms()).called(2);
  });
}
