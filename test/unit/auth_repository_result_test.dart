import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_local_data_source.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_translator_test/features/auth/domain/services/social_identity_provider.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource;

class _MockAuthLocalDataSource extends Mock implements AuthLocalDataSource;

class _MockSecureStorageService extends Mock implements SecureStorageService;

class _MockSocialIdentityProvider extends Mock
    implements SocialIdentityProvider;

void main() {
  setUpAll(() {
    registerFallbackValue(RefreshTokenRequest(refreshToken: 'refresh-token'));
  });

  test(
    'logout returns a remote failure and still clears the local token',
    () async {
      final remoteDataSource = _MockAuthRemoteDataSource();
      final localDataSource = _MockAuthLocalDataSource();
      final storageService = _MockSecureStorageService();
      when(() => remoteDataSource.logout(any()))
          .thenThrow(const AppException('Logout denied', statusCode: 503));
      when(storageService.clearToken).thenAnswer((_) async {});

      final repository = AuthRepositoryImpl(
        authRemoteDataSource: remoteDataSource,
        localDataSource: localDataSource,
        storageService: storageService,
        socialIdentityProvider: _MockSocialIdentityProvider(),
      );
      final result = await repository.logout(refreshToken: 'refresh-token');

      expect(
        result.match((failure) => failure, (_) => null),
        const AppFailure('Logout denied', statusCode: 503),
      );
      verify(storageService.clearToken).called(1);
    },
  );
}
