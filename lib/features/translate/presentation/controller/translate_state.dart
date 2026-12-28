part of 'translate_cubit.dart';

@immutable
sealed class TranslateState;

final class TranslateInitial extends TranslateState;

final class TranslateLoading extends TranslateState;

final class TranslateLoaded extends TranslateState {
  new({
    required this.translation,
    this.sourceLanguage = 'ENGLISH',
    this.targetLanguage = 'ARABIC',
  });

  final TranslationEntity translation;
  final String sourceLanguage;
  final String targetLanguage;
}

final class TranslateFailure extends TranslateState {
  new({required this.message});

  final String message;
}
