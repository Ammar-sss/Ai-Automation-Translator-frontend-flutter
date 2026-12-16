import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

class MockVocabularyRepository extends Mock implements VocabularyRepository {}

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
      Term(
        id: 0,
        termWord: 'dummy',
        termDefinitions: {},
        termExamples: {},
        exampleDefinitions: {},
      ),
    );
  });

  late MockVocabularyRepository mockRepo;
  late VocabularyCubit cubit;

  setUp(() {
    mockRepo = MockVocabularyRepository();
    cubit = VocabularyCubit(mockRepo);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is VocabularyInitial', () {
    expect(cubit.state, isA<VocabularyInitial>());
  });

  group('getAllTerms', () {
    final List<Term> terms = [
      Term(
        id: 1,
        termWord: 'apple',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        termDefinitions: {},
        termExamples: {},
        exampleDefinitions: {},
      ),
      Term(
        id: 2,
        termWord: 'book',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        termDefinitions: {},
        termExamples: {},
        exampleDefinitions: {},
      ),
    ];

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoading, VocabularyLoaded] on success',
      build: () {
        when(() => mockRepo.getAllTerms()).thenAnswer(
          (_) async => ApiResponse<List<Term>>(
            data: terms,
            message: 'Success',
            statusCode: 200,
          ),
        );
        when(() => mockRepo.updateLocalTerms(any())).thenAnswer((_) async {});
        return cubit;
      },
      act: (c) => c.getAllTerms(),
      expect: () => [
        isA<VocabularyLoading>(),
        isA<VocabularyLoaded>().having((s) => s.terms.length, 'length', 2),
      ],
    );

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoading, VocabularyFailure] on error',
      build: () {
        when(() => mockRepo.getAllTerms()).thenThrow(Exception('Fetch error'));
        return cubit;
      },
      act: (c) => c.getAllTerms(),
      expect: () => [
        isA<VocabularyLoading>(),
        isA<VocabularyFailure>().having(
          (s) => s.message,
          'message',
          'Fetch error',
        ),
      ],
    );
  });

  group('getTermById', () {
    final term = Term(
      id: 1,
      termWord: 'apple',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      termDefinitions: {},
      termExamples: {},
      exampleDefinitions: {},
    );

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularyLoading, TermDetailLoaded] on success',
      build: () {
        when(() => mockRepo.getTermById(1)).thenAnswer(
          (_) async => ApiResponse<Term>(
            data: term,
            message: 'Success',
            statusCode: 200,
          ),
        );
        return cubit;
      },
      act: (c) => c.getTermById(1),
      expect: () => [
        isA<VocabularyLoading>(),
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
    final savedTerm = Term(
      id: 10,
      termWord: 'apple',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      termDefinitions: {},
      termExamples: {},
      exampleDefinitions: {},
    );

    blocTest<VocabularyCubit, VocabularyState>(
      'emits [VocabularySaving, TermSavedSuccess] on success',
      build: () {
        when(() => mockRepo.confirmTermSave(any())).thenAnswer(
          (_) async => ApiResponse<Term>(
            data: savedTerm,
            message: 'Saved',
            statusCode: 201,
          ),
        );
        when(() => mockRepo.updateLocalTerm(any())).thenAnswer((_) async {});
        return cubit;
      },
      act: (c) => c.confirmTermSave(request),
      expect: () => [
        isA<VocabularySaving>(),
        isA<TermSavedSuccess>().having((s) => s.term.id, 'id', 10),
      ],
    );
  });

  test('reset clears cachedTerms and resets state to VocabularyInitial', () {
    cubit.reset();
    expect(cubit.state, isA<VocabularyInitial>());
    expect(cubit.cachedTerms, isEmpty);
  });
}
