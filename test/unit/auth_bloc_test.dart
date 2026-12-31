import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/domain/entities/auth_session_entity.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';

import '../support/either_test_helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository;

class MockSecureStorageService extends Mock implements SecureStorageService;

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockSecureStorageService mockStorageService;
  late AuthBloc authBloc;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockStorageService = MockSecureStorageService();
    authBloc = AuthBloc(
      authRepository: mockAuthRepository,
      storageService: mockStorageService,
    );
  });

  tearDown(() async {
    await authBloc.close();
  });

  test('initial state should be AuthInitial', () {
    expect(authBloc.state, isA<AuthInitial>());
  });

  group('AuthCheckRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthAuthenticated] when storage has access token',
      build: () {
        when(() => mockStorageService.hasAccessToken())
            .thenAnswer((_) async => true);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [isA<AuthAuthenticated>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthUnAuthenticated] when storage does not have access token',
      build: () {
        when(() => mockStorageService.hasAccessToken())
            .thenAnswer((_) async => false);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [isA<AuthUnAuthenticated>()],
    );
  });

  group('AuthLoginRequested', () {
    const testUser = UserEntity(
      id: 1,
      username: 'tester',
      email: 'test@example.com',
      enabled: true,
    );
    const session = AuthSessionEntity(
      token: 'access_123',
      refreshToken: 'refresh_123',
      expiresIn: 3600,
      refreshExpiresIn: 86400,
      user: testUser,
      roles: ['ROLE_USER'],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] on successful login',
      build: () {
        when(
          () => mockAuthRepository.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => right(session));
        when(() => mockStorageService.getLastUserId())
            .thenAnswer((_) async => 1);
        when(() => mockStorageService.saveLastUserId(any()))
            .thenAnswer((_) async {});
        when(() => mockStorageService.saveUserJson(any()))
            .thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) => bloc.add(
        AuthLoginRequested(email: 'test@example.com', password: 'password'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>().having(
          (s) => s.user?.username,
          'username',
          'tester',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] on login error',
      build: () {
        when(
          () => mockAuthRepository.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => left('Invalid credentials'));
        return authBloc;
      },
      act: (bloc) => bloc.add(
        AuthLoginRequested(email: 'test@example.com', password: 'wrong'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthFailure>().having(
          (s) => s.message,
          'message',
          'Invalid credentials',
        ),
      ],
    );
  });

  group('social authentication', () {
    const testUser = UserEntity(
      id: 7,
      username: 'social-user',
      email: 'social@example.com',
      enabled: true,
      googleLinked: true,
      emailVerified: true,
      linkedProviders: ['google'],
    );
    const session = AuthSessionEntity(
      token: 'api_access_token',
      refreshToken: 'api_refresh_token',
      expiresIn: 900,
      refreshExpiresIn: 86400,
      user: testUser,
      roles: ['ROLE_USER'],
    );

    blocTest<AuthBloc, AuthState>(
      'persists the returned username and email after social login',
      build: () {
        when(() => mockAuthRepository.socialLogin(provider: 'google'))
            .thenAnswer((_) async => right(session));
        when(() => mockStorageService.getLastUserId())
            .thenAnswer((_) async => testUser.id);
        when(() => mockStorageService.saveLastUserId(any()))
            .thenAnswer((_) async {});
        when(() => mockStorageService.saveUserJson(any()))
            .thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthSocialLoginRequested(provider: 'google')),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>()
            .having((state) => state.user?.username, 'username', 'social-user')
            .having((state) => state.user?.email, 'email', 'social@example.com')
            .having((state) => state.user?.googleLinked, 'Google linked', true),
      ],
      verify: (_) {
        final savedUser = jsonDecode(
          verify(() => mockStorageService.saveUserJson(captureAny()))
                  .captured
                  .single
              as String,
        ) as Map<String, dynamic>;
        expect(savedUser['google_linked'], isTrue);
        expect(savedUser['email_verified'], isTrue);
        expect(savedUser['linked_providers'], ['google']);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'preserves the signed-in user while linking a provider',
      seed: () => AuthAuthenticated(user: testUser),
      build: () {
        when(
          () => mockAuthRepository.linkSocialIdentity(
            provider: 'google',
            expectedUserId: testUser.id,
          ),
        ).thenAnswer((_) async => right(session));
        when(() => mockStorageService.getLastUserId())
            .thenAnswer((_) async => testUser.id);
        when(() => mockStorageService.saveLastUserId(any()))
            .thenAnswer((_) async {});
        when(() => mockStorageService.saveUserJson(any()))
            .thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) =>
          bloc.add(AuthSocialLinkRequested(provider: 'google', user: testUser)),
      expect: () => [
        isA<AuthSocialLinking>(),
        isA<AuthAuthenticated>().having(
          (state) => state.user?.id,
          'local user id',
          testUser.id,
        ),
      ],
    );
  });

  group('AuthRegisterRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthCodeRequired] on successful registration',
      build: () {
        when(
          () => mockAuthRepository.register(
            username: any(named: 'username'),
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => rightUnit());
        return authBloc;
      },
      act: (bloc) => bloc.add(
        AuthRegisterRequested(
          username: 'test',
          email: 'test@example.com',
          password: 'password',
        ),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthCodeRequired>().having(
          (s) => s.email,
          'email',
          'test@example.com',
        ),
      ],
    );
  });

  group('AuthVerifyCodeRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthVerificationSuccess] on successful code verification',
      build: () {
        when(
          () => mockAuthRepository.verifyCode(
            email: any(named: 'email'),
            code: any(named: 'code'),
          ),
        ).thenAnswer((_) async => rightUnit());
        return authBloc;
      },
      act: (bloc) => bloc.add(
        AuthVerifyCodeRequested(email: 'test@example.com', code: '123456'),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthVerificationSuccess>()],
    );
  });

  group('AuthLogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLogoutLoading, AuthUnAuthenticated] and clears storage on logout',
      build: () {
        when(() => mockStorageService.getRefreshToken())
            .thenAnswer((_) async => 'refresh_token');
        when(
          () => mockAuthRepository.logout(
            refreshToken: any(named: 'refreshToken'),
          ),
        ).thenAnswer((_) async => rightUnit());
        when(() => mockStorageService.clearToken()).thenAnswer((_) async {});
        when(() => mockStorageService.clearLastUserId())
            .thenAnswer((_) async {});
        when(() => mockStorageService.clearPracticedDates())
            .thenAnswer((_) async {});
        when(() => mockAuthRepository.clearLocalData())
            .thenAnswer((_) async => rightUnit());
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthLogoutRequested()),
      expect: () => [isA<AuthLogoutLoading>(), isA<AuthUnAuthenticated>()],
    );
  });

  group('AuthDeleteMyAccountRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits unauthenticated after the account deletion succeeds',
      build: () {
        when(
          () => mockAuthRepository.deleteMyAccount(
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => rightUnit());
        when(() => mockStorageService.clearToken()).thenAnswer((_) async {});
        when(() => mockStorageService.clearLastUserId())
            .thenAnswer((_) async {});
        when(() => mockStorageService.clearPracticedDates())
            .thenAnswer((_) async {});
        when(() => mockAuthRepository.clearLocalData())
            .thenAnswer((_) async => rightUnit());
        return authBloc;
      },
      seed: () => AuthAuthenticated(user: null),
      act: (bloc) =>
          bloc.add(AuthDeleteMyAccountRequested(password: 'Password1!')),
      expect: () => [isA<AuthUnAuthenticated>()],
      verify: (_) {
        verify(
          () => mockAuthRepository.deleteMyAccount(
            password: any(named: 'password'),
          ),
        ).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'preserves authentication and emits an error if deletion fails',
      build: () {
        when(
          () => mockAuthRepository.deleteMyAccount(
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => left('Deletion failed'));
        return authBloc;
      },
      seed: () => AuthAuthenticated(user: null),
      act: (bloc) =>
          bloc.add(AuthDeleteMyAccountRequested(password: 'Password1!')),
      expect: () => [
        isA<AuthAccountDeletionFailure>().having(
          (state) => state.message,
          'message',
          'Deletion failed',
        ),
      ],
    );
  });

  group('Password Reset', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthPasswordResetCodeSent] when requestPasswordReset succeeds',
      build: () {
        when(
          () => mockAuthRepository.requestPasswordReset(
            email: any(named: 'email'),
          ),
        ).thenAnswer((_) async => rightUnit());
        return authBloc;
      },
      act: (bloc) =>
          bloc.add(AuthPasswordResetRequested(email: 'test@example.com')),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthPasswordResetCodeSent>().having(
          (s) => s.email,
          'email',
          'test@example.com',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthPasswordResetSuccess] when resetPassword succeeds',
      build: () {
        when(
          () => mockAuthRepository.resetPassword(
            email: any(named: 'email'),
            code: any(named: 'code'),
            newPassword: any(named: 'newPassword'),
          ),
        ).thenAnswer((_) async => rightUnit());
        return authBloc;
      },
      act: (bloc) => bloc.add(
        AuthPasswordResetConfirmed(
          email: 'test@example.com',
          code: '123456',
          newPassword: 'Password1!',
        ),
      ),
      expect: () => [isA<AuthLoading>(), isA<AuthPasswordResetSuccess>()],
    );
  });

  group('AuthSessionExpired', () {
    blocTest<AuthBloc, AuthState>(
      'clears storage token and emits [AuthUnAuthenticated]',
      build: () {
        when(() => mockStorageService.clearToken()).thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthSessionExpired()),
      expect: () => [isA<AuthUnAuthenticated>()],
      verify: (_) {
        verify(() => mockStorageService.clearToken()).called(1);
      },
    );
  });
}
