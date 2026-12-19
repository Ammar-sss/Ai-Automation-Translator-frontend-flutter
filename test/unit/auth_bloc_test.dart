import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/models/login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/login_response.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/models/register_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/user/data/models/user.dart';

class MockAuthRepository extends Mock implements AuthRepository;

class MockSecureStorageService extends Mock implements SecureStorageService;

void main() {
  setUpAll(() {
    registerFallbackValue(
      LoginRequest(email: 'test@example.com', password: 'password'),
    );
    registerFallbackValue(
      RegisterRequest(
        username: 'test',
        email: 'test@example.com',
        password: 'password',
      ),
    );
    registerFallbackValue(
      VerifyCodeRequest(email: 'test@example.com', code: '123456'),
    );
    registerFallbackValue(ResendCodeRequest(email: 'test@example.com'));
    registerFallbackValue(RefreshTokenRequest(refreshToken: 'dummy'));
  });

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

  tearDown(() {
    authBloc.close();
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
    final testUser = User(
      id: 1,
      username: 'tester',
      email: 'test@example.com',
      enabled: true,
    );
    final loginResponse = LoginResponse(
      token: 'access_123',
      refreshToken: 'refresh_123',
      expiresIn: 3600,
      refreshExpiresIn: 86400,
      user: testUser,
      roles: const ['ROLE_USER'],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] on successful login',
      build: () {
        when(() => mockAuthRepository.login(any()))
            .thenAnswer((_) async => loginResponse);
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
        when(() => mockAuthRepository.login(any()))
            .thenThrow(Exception('Invalid credentials'));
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

  group('AuthRegisterRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthCodeRequired] on successful registration',
      build: () {
        when(() => mockAuthRepository.register(any())).thenAnswer((_) async {});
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
        when(() => mockAuthRepository.verifyCode(any()))
            .thenAnswer((_) async {});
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
        when(() => mockAuthRepository.logout(any())).thenAnswer((_) async {});
        when(() => mockStorageService.clearToken()).thenAnswer((_) async {});
        when(() => mockStorageService.clearLastUserId())
            .thenAnswer((_) async {});
        when(() => mockAuthRepository.clearLocalData())
            .thenAnswer((_) async {});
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
        when(() => mockAuthRepository.deleteMyAccount())
            .thenAnswer((_) async {});
        return authBloc;
      },
      seed: () => AuthAuthenticated(user: null),
      act: (bloc) => bloc.add(AuthDeleteMyAccountRequested()),
      expect: () => [isA<AuthUnAuthenticated>()],
      verify: (_) {
        verify(() => mockAuthRepository.deleteMyAccount()).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'preserves authentication and emits an error if deletion fails',
      build: () {
        when(() => mockAuthRepository.deleteMyAccount())
            .thenThrow(Exception('Deletion failed'));
        return authBloc;
      },
      seed: () => AuthAuthenticated(user: null),
      act: (bloc) => bloc.add(AuthDeleteMyAccountRequested()),
      expect: () => [
        isA<AuthAccountDeletionFailure>().having(
          (state) => state.message,
          'message',
          'Deletion failed',
        ),
      ],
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
