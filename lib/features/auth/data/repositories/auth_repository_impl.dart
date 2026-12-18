import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_local_data_source.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:smart_translator_test/features/auth/data/models/login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/login_response.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/models/register_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  new({
    required this.authRemoteDataSource,
    required this.storageService,
    AuthLocalDataSource? localDataSource,
  }) : localDataSource = localDataSource ?? AuthLocalDataSourceImpl();

  final AuthRemoteDataSource authRemoteDataSource;
  final AuthLocalDataSource localDataSource;
  final SecureStorageService storageService;

  @override
  Future<LoginResponse> login(LoginRequest loginRequest) async {
    try {
      final response = await authRemoteDataSource.login(loginRequest);
      await storageService.saveToken(response.token, response.refreshToken);
      return response;
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Login failed. Please check your credentials.',
      );
    }
  }

  @override
  Future<void> register(RegisterRequest registerRequest) async {
    try {
      await authRemoteDataSource.register(registerRequest);
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Registration failed. Please try again.',
      );
    }
  }

  @override
  Future<void> verifyCode(VerifyCodeRequest request) async {
    try {
      await authRemoteDataSource.verifyCode(request);
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Verification failed. Invalid or expired code.',
      );
    }
  }

  @override
  Future<void> resendCode(ResendCodeRequest request) async {
    try {
      await authRemoteDataSource.resendCode(request);
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to resend verification code. Please try again.',
      );
    }
  }

  @override
  Future<LoginResponse> refreshToken(RefreshTokenRequest request) async {
    try {
      final response = await authRemoteDataSource.refreshToken(request);
      await storageService.saveToken(response.token, response.refreshToken);
      return response;
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Session expired. Please log in again.',
      );
    }
  }

  @override
  Future<void> logout(RefreshTokenRequest request) async {
    try {
      await authRemoteDataSource.logout(request);
    } catch (e, st) {
      AppLogger.warning('AuthRepositoryImpl.logout network call failed', e, st);
    } finally {
      await storageService.clearToken();
    }
  }

  @override
  Future<void> clearLocalData() async {
    await localDataSource.clearAllData();
  }

  @override
  Future<void> deleteMyAccount() async {
    try {
      await authRemoteDataSource.deleteMyAccount();
    } catch (e) {
      throw ApiErrorHandler.handle(
        e,
        fallback: 'Failed to delete account. Please try again.',
      );
    }

    await storageService.clearToken();
    await storageService.clearLastUserId();
    try {
      await localDataSource.clearAllData();
    } catch (e, st) {
      AppLogger.warning(
        'AuthRepositoryImpl.deleteMyAccount local data cleanup failed',
        e,
        st,
      );
    }
  }
}
