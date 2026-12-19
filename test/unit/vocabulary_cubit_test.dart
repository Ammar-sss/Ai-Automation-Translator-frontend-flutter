import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

class MockVocabularyRepository extends Mock implements VocabularyRepository;

void main() {
  setUpAll(() {
    registerFallbackValue(
      SaveTermRequest(
        termWord: 'apple',
        sourceLanguage: TranslationLanguage.english,
        targetLanguage: TranslationLanguage.arabic,
        termDefinitions: {'a fruit'},
        exampleSentence: 'I ate an apple',
        exampleDefinition: 'Comí una manzana',
      ),
    );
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
    when(() => mockRepo.getLocalTerms()).thenAnswer((_) async => []);
    cubit = VocabularyCubit(mockRepo);
  });

  tearDown(() {
    cubit.close();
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
        when(() => mockRepo.getAllTerms()).thenAnswer(
          (_) async => ApiResponse<List<TermEntity>>(
            data: termEntities,
            message: 'Success',
            statusCode: 200,
          ),
        );
        when(() => mockRepo.updateLocalTerms(any())).thenAnswer((_) async {});
        return cubit;
      },
      act: (c) => c.getAllTerms(),
      expect: () => [
        isA<VocabularyLoaded>().having((s) => s.isLoading, 'isLoading', true),
        isA<VocabularyLoaded>().having((s) => s.terms.length, 'length', 2),
      ],
    );

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoaded (loading), VocabularyLoaded (error)] on error',
      build: () {
        when(() => mockRepo.getAllTerms()).thenThrow(Exception('Fetch error'));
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
        when(() => mockRepo.getTermById(1)).thenAnswer(
          (_) async => ApiResponse<TermEntity>(
            data: termEntity,
            message: 'Success',
            statusCode: 200,
          ),
        );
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
    final request = SaveTermRequest(
      termWord: 'apple',
      sourceLanguage: TranslationLanguage.english,
      targetLanguage: TranslationLanguage.arabic,
      termDefinitions: {'fruit'},
      exampleSentence: 'An apple a day',
      exampleDefinition: 'Tuffaha',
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
        ).thenAnswer(
          (_) async => ApiResponse<TermEntity>(
            data: savedEntity,
            message: 'Saved',
            statusCode: 201,
          ),
        );
        when(() => mockRepo.updateLocalTerm(any())).thenAnswer((_) async {});
        return cubit;
      },
      act: (c) => c.confirmTermSave(request),
      expect: () => [
        isA<VocabularyLoaded>().having((s) => s.isSaving, 'isSaving', true),
        isA<VocabularyLoaded>().having((s) => s.savedTerm?.id, 'id', 10),
      ],
    );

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
        ).thenAnswer(
          (_) async => ApiResponse<TermEntity>(
            data: savedEntity,
            message: 'Saved',
            statusCode: 201,
          ),
        );
        when(() => mockRepo.updateLocalTerm(any())).thenAnswer((_) async {});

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
  });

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
      when(() => mockRepo.getLocalTerms()).thenAnswer((_) async => localTerms);
      when(() => mockRepo.getAllTerms()).thenAnswer(
        (_) async => ApiResponse<List<TermEntity>>(
          data: localTerms,
          message: 'Success',
          statusCode: 200,
        ),
      );
      when(() => mockRepo.updateLocalTerms(any())).thenAnswer((_) async {});
      when(() => mockRepo.deleteTermById(41)).thenAnswer(
        (_) async =>
            ApiResponse<void>(statusCode: 204, message: 'Deleted', data: null),
      );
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

  test('reset clears cachedTerms and resets state to VocabularyInitial', () {
    cubit.reset();
    expect(cubit.state, isA<VocabularyInitial>());
    expect(cubit.cachedTerms, isEmpty);
    expect(cubit.syncedTerms, isEmpty);
  });
}
