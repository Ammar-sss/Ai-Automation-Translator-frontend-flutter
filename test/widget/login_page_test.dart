import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/domain/entities/auth_session_entity.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/login_page.dart';

import '../support/either_test_helpers.dart';
import 'localized_test_app.dart';

class FakeAuthRepository implements AuthRepository {
  String? loginEmail;
  String? loginPassword;

  @override
  Future<Either<AppFailure, AuthSessionEntity>> socialLogin({
    required String provider,
  }) async => left('Not used in this test');

  @override
  Future<Either<AppFailure, AuthSessionEntity>> linkSocialIdentity({
    required String provider,
    required int expectedUserId,
  }) async => left('Not used in this test');

  @override
  Future<Either<AppFailure, Unit>> clearLocalData() async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> deleteMyAccount({
    required String password,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> requestPasswordReset({
    required String email,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> login({
    required String email,
    required String password,
  }) async {
    loginEmail = email;
    loginPassword = password;
    return right(
      const AuthSessionEntity(
        token: 'token',
        refreshToken: 'refresh',
        expiresIn: 3600,
        refreshExpiresIn: 7200,
        user: null,
        roles: [],
      ),
    );
  }

  @override
  Future<Either<AppFailure, Unit>> logout({
    required String refreshToken,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> refreshToken({
    required String refreshToken,
  }) async => right(
    const AuthSessionEntity(
      token: 'token2',
      refreshToken: 'refresh2',
      expiresIn: 3600,
      refreshExpiresIn: 7200,
      user: null,
      roles: [],
    ),
  );

  @override
  Future<Either<AppFailure, Unit>> register({
    required String username,
    required String email,
    required String password,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> resendCode({required String email}) async =>
      rightUnit();

  @override
  Future<Either<AppFailure, Unit>> verifyCode({
    required String email,
    required String code,
    String password = '',
  }) async => rightUnit();
}

class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => null;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {}

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {}
}

class MockServerHealthService extends Mock implements ServerHealthService;

void main() {
  testWidgets(
    'LoginPage renders and handles login submission with mocked server health',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final authRepository = FakeAuthRepository();
      final secureStorage = SecureStorageService(storage: FakeSecureStorage());
      final authBloc = AuthBloc(
        authRepository: authRepository,
        storageService: secureStorage,
      );
      final networkCubit = NetworkCubit();
      final mockHealthService = MockServerHealthService();
      when(
        () => mockHealthService.isServerAlive(
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => true);

      final serverHealthCubit = ServerHealthCubit(
        service: mockHealthService,
        networkCubit: networkCubit,
      );
      addTearDown(() async {
        await serverHealthCubit.close();
        await authBloc.close();
        await networkCubit.close();
      });

      await tester.pumpWidget(
        LocalizedTestApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<NetworkCubit>.value(value: networkCubit),
              BlocProvider<ServerHealthCubit>.value(value: serverHealthCubit),
            ],
            child: const LoginPage(),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 300));

      // Verify initial UI elements
      expect(find.text('Welcome Back!'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));

      // Enter email and password
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'USER@EXAMPLE.COM',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');

      // Tap Login button
      await tester.tap(find.text('Login'));
      await tester.pump(const Duration(milliseconds: 500));

      // Verify state transitioned to AuthAuthenticated upon successful login submission
      expect(authBloc.state, isA<AuthAuthenticated>());
      expect(authRepository.loginEmail, 'user@example.com');
    },
  );
}
