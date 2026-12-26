part of 'practice_cubit.dart';

@immutable
sealed class PracticeState {
  const new();
}

final class PracticeInitial extends PracticeState {
  const new();
}

final class PracticeLoading extends PracticeState {
  const new();
}

final class PracticeLoaded extends PracticeState {
  const new({required this.terms});

  final List<TermEntity> terms;
}

final class PracticeFailure extends PracticeState {
  const new({required this.message});

  final String message;
}
