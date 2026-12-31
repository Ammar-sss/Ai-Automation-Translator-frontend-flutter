import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_local_data_source.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:smart_translator_test/features/auth/data/models/login_response.dart';
import 'package:smart_translator_test/features/auth/data/models/social_login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_nonce_response.dart';
import 'package:smart_translator_test/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_translator_test/features/auth/domain/services/social_identity_provider.dart';
import 'package:smart_translator_test/features/user/data/models/user.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource;

class _MockAuthLocalDataSource extends Mock implements AuthLocalDataSource;

class _MockSecureStorageService extends Mock implements SecureStorageService;

class _MockSocialIdentityProvider extends Mock
    implements SocialIdentityProvider;

void main() {
  late _MockAuthRemoteDataSource remoteDataSource;
  late _MockAuthLocalDataSource localDataSource;
  late _MockSecureStorageService storageService;
  late _MockSocialIdentityProvider identityProvider;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      const SocialLoginRequest(
        provider: 'google',
        idToken: 'test-token',
        nonce: 'test-nonce',
      ),
    );
  });

  setUp(() {
    remoteDataSource = _MockAuthRemoteDataSource();
    localDataSource = _MockAuthLocalDataSource();
    storageService = _MockSecureStorageService();
    identityProvider = _MockSocialIdentityProvider();
    repository = AuthRepositoryImpl(
      authRemoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      storageService: storageService,
      socialIdentityProvider: identityProvider,
    );
  });

  test('uses the server nonce and persists the normal API session', () async {
    when(() => remoteDataSource.issueSocialNonce('google')).thenAnswer(
      (_) async => const SocialNonceResponse(
        nonce: 'server-issued-nonce',
        expiresIn: 300,
      ),
    );
    when(
      () => identityProvider.acquireIdToken(
        provider: 'google',
        nonce: 'server-issued-nonce',
      ),
    ).thenAnswer((_) async => 'provider-id-token');
    when(() => remoteDataSource.socialLogin(any())).thenAnswer(
      (_) async => LoginResponse(
        token: 'api-access-token',
        refreshToken: 'api-refresh-token',
        expiresIn: 900,
        refreshExpiresIn: 86400,
        user: const User(
          id: 21,
          username: 'google-user',
          email: 'google@example.com',
          enabled: true,
        ),
        roles: const ['ROLE_USER'],
      ),
    );
    when(() => storageService.saveToken(any(), any())).thenAnswer((_) async {});

    final result = await repository.socialLogin(provider: 'google');

    expect(
      result.match((failure) => failure, (session) => session.user?.email),
      'google@example.com',
    );
    final request =
        verify(() => remoteDataSource.socialLogin(captureAny())).captured.single
            as SocialLoginRequest;
    expect(request.provider, 'google');
    expect(request.idToken, 'provider-id-token');
    expect(request.nonce, 'server-issued-nonce');
    verify(
      () => storageService.saveToken('api-access-token', 'api-refresh-token'),
    ).called(1);
  });

  test(
    'does not exchange or persist a session when sign-in is cancelled',
    () async {
      when(() => remoteDataSource.issueSocialNonce('google')).thenAnswer(
        (_) async =>
            const SocialNonceResponse(nonce: 'fresh-nonce', expiresIn: 300),
      );
      when(
        () => identityProvider.acquireIdToken(
          provider: 'google',
          nonce: 'fresh-nonce',
        ),
      ).thenAnswer((_) async => null);

      final result = await repository.socialLogin(provider: 'google');

      expect(
        result.match((failure) => failure.errorCode, (_) => null),
        'SOCIAL_SIGN_IN_CANCELLED',
      );
      verifyNever(() => remoteDataSource.socialLogin(any()));
      verifyNever(() => storageService.saveToken(any(), any()));
    },
  );

  test(
    'refuses to persist a link response for a different local user',
    () async {
      when(() => remoteDataSource.issueSocialNonce('google')).thenAnswer(
        (_) async =>
            const SocialNonceResponse(nonce: 'fresh-nonce', expiresIn: 300),
      );
      when(
        () => identityProvider.acquireIdToken(
          provider: 'google',
          nonce: 'fresh-nonce',
        ),
      ).thenAnswer((_) async => 'provider-id-token');
      when(() => remoteDataSource.linkSocialIdentity(any())).thenAnswer(
        (_) async => LoginResponse(
          token: 'wrong-account-token',
          refreshToken: 'wrong-account-refresh',
          expiresIn: 900,
          refreshExpiresIn: 86400,
          user: const User(
            id: 99,
            username: 'other-user',
            email: 'other@example.com',
            enabled: true,
          ),
          roles: const ['ROLE_USER'],
        ),
      );
      when(() => storageService.getLastUserId()).thenAnswer((_) async => 21);

      final result = await repository.linkSocialIdentity(
        provider: 'google',
        expectedUserId: 21,
      );

      expect(
        result.match((failure) => failure, (_) => null),
        isA<AppFailure>(),
      );
      verifyNever(() => storageService.saveToken(any(), any()));
    },
  );
}
