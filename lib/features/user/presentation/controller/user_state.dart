part of 'user_cubit.dart';

@immutable
sealed class UserState;

final class UserInitial extends UserState;

final class UserLoading extends UserState;

final class UserLoaded extends UserState {
  new({required this.user});

  final UserEntity user;
}

final class UserFailure extends UserState {
  new({required this.message});

  final String message;
}
