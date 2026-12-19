part of 'translate_cubit.dart';

@immutable
sealed class TranslateState;

final class TranslateInitial extends TranslateState;

final class TranslateLoading extends TranslateState;

final class TranslateLoaded extends TranslateState {
  new({required this.aiResponse});

  final AiResponse aiResponse;
}

final class TranslateFailure extends TranslateState {
  new({required this.message});

  final String message;
}
