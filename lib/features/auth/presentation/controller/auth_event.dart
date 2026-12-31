part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent;

final class AuthCheckRequested extends AuthEvent;

final class AuthLoginRequested extends AuthEvent {
  new({required this.email, required this.password});

  final String email;
  final String password;
}

final class AuthSocialLoginRequested extends AuthEvent {
  new({required this.provider});

  final String provider;
}

final class AuthSocialLinkRequested extends AuthEvent {
  new({required this.provider, required this.user});

  final String provider;
  final UserEntity user;
}

final class AuthRegisterRequested extends AuthEvent {
  new({required this.email, required this.password, required this.username});

  final String username;
  final String email;
  final String password;
}

final class AuthVerifyCodeRequested extends AuthEvent {
  new({required this.email, required this.code});

  final String email;
  final String code;
}

final class AuthResendCodeRequested extends AuthEvent {
  new({required this.email});

  final String email;
}

final class AuthPasswordResetRequested extends AuthEvent {
  new({required this.email});

  final String email;
}

final class AuthPasswordResetConfirmed extends AuthEvent {
  new({required this.email, required this.code, required this.newPassword});

  final String email;
  final String code;
  final String newPassword;
}

final class AuthLogoutRequested extends AuthEvent;

final class AuthDeleteMyAccountRequested extends AuthEvent {
  new({required this.password});

  final String password;
}

final class AuthSessionExpired extends AuthEvent;
