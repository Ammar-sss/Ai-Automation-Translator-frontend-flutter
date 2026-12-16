part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent {}

final class AuthCheckRequested extends AuthEvent {}

final class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  new({required this.email, required this.password});
}

final class AuthRegisterRequested extends AuthEvent {
  final String username;
  final String email;
  final String password;

  new({required this.email, required this.password, required this.username});
}

final class AuthVerifyCodeRequested extends AuthEvent {
  final String email;
  final String code;

  new({required this.email, required this.code});
}

final class AuthResendCodeRequested extends AuthEvent {
  final String email;

  new({required this.email});
}

final class AuthLogoutRequested extends AuthEvent {}

final class AuthSessionExpired extends AuthEvent {}

final class AuthRefreshTokenRequested extends AuthEvent {}
