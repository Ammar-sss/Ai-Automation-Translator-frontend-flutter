import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/features/translate/domain/entities/translation_entity.dart';
import 'package:smart_translator_test/features/translate/domain/repositories/translate_repository.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';

part 'translate_state.dart';

@injectable
class TranslateCubit extends Cubit<TranslateState> {
  new({required this.translateRepository}) : super(TranslateInitial());

  final TranslateRepository translateRepository;

  TermEntity toTermEntity({
    required TranslationEntity translation,
    required String sourceLanguage,
    required String targetLanguage,
  }) => TermEntity(
    id: 0,
    termWord: translation.termWord,
    sourceLanguage: sourceLanguage,
    targetLanguage: targetLanguage,
    definitions: translation.termDefinitions,
    examples: translation.exampleSentence.isNotEmpty
        ? {translation.exampleSentence}
        : {},
    exampleDefinitions: translation.exampleDefinition.isNotEmpty
        ? {translation.exampleDefinition}
        : {},
  );

  Future<void> translate({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    emit(TranslateLoading());
    final result = await translateRepository.translate(
      termWord: termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    if (isClosed) return;
    result.match(
      (failure) => emit(TranslateFailure(message: failure.message)),
      (translation) => emit(TranslateLoaded(translation: translation)),
    );
  }

  void reset() {
    emit(TranslateInitial());
  }
}
