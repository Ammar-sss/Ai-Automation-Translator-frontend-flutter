import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/translate/domain/entities/translation_entity.dart';
import 'package:smart_translator_test/features/translate/domain/repositories/translate_repository.dart';
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart';

import '../support/either_test_helpers.dart';

class MockTranslateRepository extends Mock implements TranslateRepository;

void main() {
  late MockTranslateRepository mockTranslateRepository;
  late TranslateCubit translateCubit;

  setUp(() {
    mockTranslateRepository = MockTranslateRepository();
    translateCubit = TranslateCubit(
      translateRepository: mockTranslateRepository,
    );
  });

  tearDown(() async {
    await translateCubit.close();
  });

  test('initial state is TranslateInitial', () {
    expect(translateCubit.state, isA<TranslateInitial>());
  });

  group('translate', () {
    const translation = TranslationEntity(
      termWord: 'hello',
      exampleSentence: 'Hello world',
      termDefinitions: {'hola'},
      exampleDefinition: 'Hola mundo',
    );

    blocTest<TranslateCubit, TranslateState>(
      'emits [TranslateLoading, TranslateLoaded] on success',
      build: () {
        when(
          () => mockTranslateRepository.translate(
            termWord: any(named: 'termWord'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
          ),
        ).thenAnswer((_) async => right(translation));
        return translateCubit;
      },
      act: (cubit) => cubit.translate(
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'SPANISH',
      ),
      expect: () => [
        isA<TranslateLoading>(),
        isA<TranslateLoaded>().having(
          (s) => s.translation.termWord,
          'termWord',
          'hello',
        ),
      ],
    );

    blocTest<TranslateCubit, TranslateState>(
      'emits [TranslateLoading, TranslateFailure] when repository fails',
      build: () {
        when(
          () => mockTranslateRepository.translate(
            termWord: any(named: 'termWord'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
          ),
        ).thenAnswer((_) async => left('Translation failed'));
        return translateCubit;
      },
      act: (cubit) => cubit.translate(
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'SPANISH',
      ),
      expect: () => [
        isA<TranslateLoading>(),
        isA<TranslateFailure>().having(
          (s) => s.message,
          'message',
          'Translation failed',
        ),
      ],
    );

    blocTest<TranslateCubit, TranslateState>(
      'emits [TranslateLoading, TranslateFailure] on repository error',
      build: () {
        when(
          () => mockTranslateRepository.translate(
            termWord: any(named: 'termWord'),
            sourceLanguage: any(named: 'sourceLanguage'),
            targetLanguage: any(named: 'targetLanguage'),
          ),
        ).thenAnswer((_) async => left('Network error'));
        return translateCubit;
      },
      act: (cubit) => cubit.translate(
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'SPANISH',
      ),
      expect: () => [
        isA<TranslateLoading>(),
        isA<TranslateFailure>().having(
          (s) => s.message,
          'message',
          'Network error',
        ),
      ],
    );
  });

  test('reset emits TranslateInitial and clears cache', () async {
    const translation = TranslationEntity(
      termWord: 'hello',
      exampleSentence: 'Hello world',
      termDefinitions: {'hola'},
      exampleDefinition: 'Hola mundo',
    );
    when(
      () => mockTranslateRepository.translate(
        termWord: any(named: 'termWord'),
        sourceLanguage: any(named: 'sourceLanguage'),
        targetLanguage: any(named: 'targetLanguage'),
      ),
    ).thenAnswer((_) async => right(translation));

    await translateCubit.translate(
      termWord: 'hello',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'SPANISH',
    );

    translateCubit.reset();
    expect(translateCubit.state, isA<TranslateInitial>());

    await translateCubit.translate(
      termWord: 'hello',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'SPANISH',
    );
    verify(
      () => mockTranslateRepository.translate(
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'SPANISH',
      ),
    ).called(2);
  });

  test('uses memoized cache for repeated translate requests', () async {
    const translation = TranslationEntity(
      termWord: 'hello',
      exampleSentence: 'Hello world',
      termDefinitions: {'hola'},
      exampleDefinition: 'Hola mundo',
    );
    when(
      () => mockTranslateRepository.translate(
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'SPANISH',
      ),
    ).thenAnswer((_) async => right(translation));

    await translateCubit.translate(
      termWord: 'hello',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'SPANISH',
    );
    await translateCubit.translate(
      termWord: 'hello',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'SPANISH',
    );

    verify(
      () => mockTranslateRepository.translate(
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'SPANISH',
      ),
    ).called(1);
  });

  test('converts a translation into a vocabulary domain entity', () {
    const translation = TranslationEntity(
      termWord: 'hello',
      exampleSentence: 'Hello world',
      termDefinitions: {'greeting'},
      exampleDefinition: 'A greeting',
    );

    final term = translateCubit.toTermEntity(
      translation: translation,
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'SPANISH',
    );

    expect(term.id, 0);
    expect(term.termWord, 'hello');
    expect(term.sourceLanguage, 'ENGLISH');
    expect(term.targetLanguage, 'SPANISH');
    expect(term.definitions, {'greeting'});
    expect(term.examples, {'Hello world'});
    expect(term.exampleDefinitions, {'A greeting'});
  });
}
