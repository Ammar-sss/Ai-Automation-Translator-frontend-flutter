import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/util/api_response.dart';

import 'package:smart_translator_test/features/translate/data/models/ai_response.dart';
import 'package:smart_translator_test/features/translate/data/models/translate_request.dart';
import 'package:smart_translator_test/features/translate/domain/repositories/translate_repository.dart';
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart';

class MockTranslateRepository extends Mock implements TranslateRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      TranslateRequest(
        termWord: 'hello',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'SPANISH',
      ),
    );
  });

  late MockTranslateRepository mockTranslateRepository;
  late TranslateCubit translateCubit;

  setUp(() {
    mockTranslateRepository = MockTranslateRepository();
    translateCubit = TranslateCubit(
      translateRepository: mockTranslateRepository,
    );
  });

  tearDown(() {
    translateCubit.close();
  });

  test('initial state is TranslateInitial', () {
    expect(translateCubit.state, isA<TranslateInitial>());
  });

  group('translate', () {
    final aiResponse = AiResponse(
      termWord: 'hello',
      exampleSentence: 'Hello world',
      termDefinitions: {'hola'},
      exampleDefinition: 'Hola mundo',
    );
    final request = TranslateRequest(
      termWord: 'hello',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'SPANISH',
    );

    blocTest<TranslateCubit, TranslateState>(
      'emits [TranslateLoading, TranslateLoaded] on success',
      build: () {
        when(() => mockTranslateRepository.translate(any())).thenAnswer(
          (_) async => ApiResponse<AiResponse>(
            data: aiResponse,
            message: 'Success',
            statusCode: 200,
          ),
        );
        return translateCubit;
      },
      act: (cubit) => cubit.translate(request),
      expect: () => [
        isA<TranslateLoading>(),
        isA<TranslateLoaded>().having(
          (s) => s.aiResponse.termWord,
          'termWord',
          'hello',
        ),
      ],
    );

    blocTest<TranslateCubit, TranslateState>(
      'emits [TranslateLoading, TranslateFailure] when API returns null data',
      build: () {
        when(() => mockTranslateRepository.translate(any())).thenAnswer(
          (_) async => ApiResponse<AiResponse>(
            data: null,
            message: 'Translation failed',
            statusCode: 400,
          ),
        );
        return translateCubit;
      },
      act: (cubit) => cubit.translate(request),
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
        when(() => mockTranslateRepository.translate(any()))
            .thenThrow(Exception('Network error'));
        return translateCubit;
      },
      act: (cubit) => cubit.translate(request),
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

  test('reset emits TranslateInitial', () {
    translateCubit.reset();
    expect(translateCubit.state, isA<TranslateInitial>());
  });
}
