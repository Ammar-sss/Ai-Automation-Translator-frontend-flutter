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

  int _seq = 0;
  final _memo = <String, TranslationEntity>{};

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
    final seq = ++_seq;
    final key = '$sourceLanguage|$targetLanguage|${termWord.trim()}';
    final hit = _memo[key];
    if (hit != null) {
      emit(
        TranslateLoaded(
          translation: hit,
          sourceLanguage: sourceLanguage,
          targetLanguage: targetLanguage,
        ),
      );
      return;
    }

    emit(TranslateLoading());
    final result = await translateRepository.translate(
      termWord: termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    if (isClosed || seq != _seq) return;
    result.match(
      (failure) => emit(TranslateFailure(message: failure.message)),
      (translation) {
        _memo[key] = translation;
        emit(
          TranslateLoaded(
            translation: translation,
            sourceLanguage: sourceLanguage,
            targetLanguage: targetLanguage,
          ),
        );
      },
    );
  }

  void reset() {
    _seq = 0;
    _memo.clear();
    emit(TranslateInitial());
  }
}
