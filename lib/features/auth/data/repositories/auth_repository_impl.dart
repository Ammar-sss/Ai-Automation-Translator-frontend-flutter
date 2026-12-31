import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_local_data_source.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:smart_translator_test/features/auth/data/models/login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/login_response.dart';
import 'package:smart_translator_test/features/auth/data/models/password_reset_confirmation_request.dart';
import 'package:smart_translator_test/features/auth/data/models/password_reset_request.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/models/register_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/auth/domain/entities/auth_session_entity.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/domain/services/social_identity_provider.dart';
import 'package:smart_translator_test/features/user/data/models/delete_my_account_request.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  new({
    required this.authRemoteDataSource,
    required this.storageService,
    required this.localDataSource,
    required this.socialIdentityProvider,
  });

  final AuthRemoteDataSource authRemoteDataSource;
  final AuthLocalDataSource localDataSource;
  final SecureStorageService storageService;
  final SocialIdentityProvider socialIdentityProvider;

  AuthSessionEntity _mapToSession(
    LoginResponse response, {
    String? socialProvider,
  }) {
    final u = response.user;
    final isGoogle =
        socialProvider == 'google' ||
        u?.googleLinked == true ||
        u?.linkedProviders.contains('google') == true;
    return AuthSessionEntity(
      token: response.token,
      refreshToken: response.refreshToken,
      expiresIn: response.expiresIn,
      refreshExpiresIn: response.refreshExpiresIn,
      user: u == null
          ? null
          : UserEntity(
              id: u.id,
              username: u.username,
              email: u.email,
              enabled: u.enabled,
              googleLinked: isGoogle || u.googleLinked,
              emailVerified: u.emailVerified || isGoogle,
              linkedProviders: isGoogle && !u.linkedProviders.contains('google')
                  ? [...u.linkedProviders, 'google']
                  : u.linkedProviders,
            ),
      roles: response.roles,
    );
  }

  @override
  Future<Either<AppFailure, AuthSessionEntity>> login({
    required String email,
    required String password,
  }) => captureAppResult(() async {
    final response = await authRemoteDataSource.login(
      LoginRequest(email: email, password: password),
    );
    await storageService.saveToken(response.token, response.refreshToken);
    return _mapToSession(response);
  }, fallback: 'Login failed. Please check your credentials.');

  @override
  Future<Either<AppFailure, AuthSessionEntity>> socialLogin({
    required String provider,
  }) => captureAppResult(() async {
    final request = await _socialLoginRequest(provider);
    final response = await authRemoteDataSource.socialLogin(request);
    await storageService.saveToken(response.token, response.refreshToken);
    return _mapToSession(response, socialProvider: provider);
  }, fallback: 'Social sign-in failed. Please try again.');

  @override
  Future<Either<AppFailure, AuthSessionEntity>> linkSocialIdentity({
    required String provider,
    required int expectedUserId,
  }) => captureAppResult(() async {
    final request = await _socialLoginRequest(provider);
    final response = await authRemoteDataSource.linkSocialIdentity(request);
    final currentUserId = await storageService.getLastUserId();
    if (response.user?.id != expectedUserId ||
        (currentUserId != null && response.user?.id != currentUserId)) {
      throw const AppException(
        'The provider was not linked to the signed-in account.',
      );
    }
    await storageService.saveToken(response.token, response.refreshToken);
    return _mapToSession(response, socialProvider: provider);
  }, fallback: 'Could not link this social account. Please try again.');

  Future<SocialLoginRequest> _socialLoginRequest(String provider) async {
    final nonceResponse = await authRemoteDataSource.issueSocialNonce(provider);
    final idToken = await socialIdentityProvider.acquireIdToken(
      provider: provider,
      nonce: nonceResponse.nonce,
    );
    if (idToken == null || idToken.isEmpty) {
      throw const AppException(
        'Social sign-in was cancelled.',
        errorCode: 'SOCIAL_SIGN_IN_CANCELLED',
      );
    }
    return SocialLoginRequest(
      provider: provider,
      idToken: idToken,
      nonce: nonceResponse.nonce,
    );
  }

  @override
  Future<Either<AppFailure, Unit>> register({
    required String username,
    required String email,
    required String password,
  }) => captureAppResult(() async {
    await authRemoteDataSource.register(
      RegisterRequest(username: username, email: email, password: password),
    );
    return unit;
  }, fallback: 'Registration failed. Please try again.');

  @override
  Future<Either<AppFailure, Unit>> verifyCode({
    required String email,
    required String code,
  }) => captureAppResult(() async {
    await authRemoteDataSource.verifyCode(
      VerifyCodeRequest(email: email, code: code),
    );
    return unit;
  }, fallback: 'Verification failed. Invalid or expired code.');

  @override
  Future<Either<AppFailure, Unit>> resendCode({required String email}) =>
      captureAppResult(() async {
        await authRemoteDataSource.resendCode(ResendCodeRequest(email: email));
        return unit;
      }, fallback: 'Failed to resend verification code. Please try again.');

  @override
  Future<Either<AppFailure, Unit>> requestPasswordReset({
    required String email,
  }) => captureAppResult(() async {
    await authRemoteDataSource.requestPasswordReset(
      PasswordResetRequest(email: email),
    );
    return unit;
  }, fallback: 'Failed to request password reset. Please try again.');

  @override
  Future<Either<AppFailure, Unit>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => captureAppResult(() async {
    await authRemoteDataSource.resetPassword(
      PasswordResetConfirmationRequest(
        email: email,
        code: code,
        newPassword: newPassword,
      ),
    );
    return unit;
  }, fallback: 'Failed to reset password. Invalid or expired code.');

  @override
  Future<Either<AppFailure, AuthSessionEntity>> refreshToken({
    required String refreshToken,
  }) => captureAppResult(() async {
    final response = await authRemoteDataSource.refreshToken(
      RefreshTokenRequest(refreshToken: refreshToken),
    );
    await storageService.saveToken(response.token, response.refreshToken);
    return _mapToSession(response);
  }, fallback: 'Session expired. Please log in again.');

  @override
  Future<Either<AppFailure, Unit>> logout({
    required String refreshToken,
  }) async {
    AppFailure? logoutFailure;
    try {
      await authRemoteDataSource.logout(
        RefreshTokenRequest(refreshToken: refreshToken),
      );
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        'AuthRepositoryImpl.logout network call failed',
        error,
        stackTrace,
      );
      logoutFailure = AppFailure.fromError(
        error,
        fallback: 'Failed to log out. Please try again.',
      );
    }

    try {
      await storageService.clearToken();
    } on Object catch (error) {
      return Left(
        AppFailure.fromError(
          error,
          fallback: 'Failed to clear local session data.',
        ),
      );
    }

    return logoutFailure == null ? const Right(unit) : Left(logoutFailure);
  }

  @override
  Future<Either<AppFailure, Unit>> clearLocalData() =>
      captureAppResult(() async {
        await localDataSource.clearAllData();
        return unit;
      });

  @override
  Future<Either<AppFailure, Unit>> deleteMyAccount({
    required String password,
  }) => captureAppResult(() async {
    await authRemoteDataSource.deleteMyAccount(
      DeleteMyAccountRequest(password: password),
    );
    await storageService.clearToken();
    await storageService.clearLastUserId();
    try {
      await localDataSource.clearAllData();
    } on Object catch (e, st) {
      AppLogger.warning(
        'AuthRepositoryImpl.deleteMyAccount local data cleanup failed',
        e,
        st,
      );
    }
    return unit;
  }, fallback: 'Failed to delete account. Please try again.');
}
