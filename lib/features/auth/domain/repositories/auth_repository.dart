import 'package:fpdart/fpdart.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';

import '../entities/auth_session_entity.dart';

abstract class AuthRepository {
  Future<Either<AppFailure, AuthSessionEntity>> login({
    required String email,
    required String password,
  });
  Future<Either<AppFailure, AuthSessionEntity>> socialLogin({
    required String provider,
  });
  Future<Either<AppFailure, AuthSessionEntity>> linkSocialIdentity({
    required String provider,
    required int expectedUserId,
  });
  Future<Either<AppFailure, Unit>> register({
    required String username,
    required String email,
    required String password,
  });
  Future<Either<AppFailure, Unit>> verifyCode({
    required String email,
    required String code,
  });
  Future<Either<AppFailure, Unit>> resendCode({required String email});
  Future<Either<AppFailure, Unit>> requestPasswordReset({
    required String email,
  });
  Future<Either<AppFailure, Unit>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
  Future<Either<AppFailure, AuthSessionEntity>> refreshToken({
    required String refreshToken,
  });
  Future<Either<AppFailure, Unit>> logout({required String refreshToken});
  Future<Either<AppFailure, Unit>> deleteMyAccount({required String password});
  Future<Either<AppFailure, Unit>> clearLocalData();
}
