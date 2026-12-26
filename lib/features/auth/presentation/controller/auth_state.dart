part of 'auth_bloc.dart';

@immutable
sealed class AuthState;

final class AuthInitial extends AuthState;

final class AuthAuthenticated extends AuthState {
  new({required this.user});

  final UserEntity? user;
}

final class AuthUnAuthenticated extends AuthState;

final class AuthRegistrationSuccess extends AuthState;

final class AuthCodeRequired extends AuthState {
  new({required this.email, this.password = ''});

  final String email;
  final String password;
}

final class AuthVerificationSuccess extends AuthState;

final class AuthCodeResent extends AuthState;

final class AuthPasswordResetCodeSent extends AuthState {
  new({required this.email});

  final String email;
}

final class AuthPasswordResetSuccess extends AuthState;

final class AuthLoading extends AuthState;

final class AuthLogoutLoading extends AuthState;

final class AuthAccountDeletionFailure extends AuthState {
  new({required this.message, required this.user});

  final String message;
  final UserEntity? user;
}

final class AuthFailure extends AuthState {
  new({required this.message});

  final String message;
}
