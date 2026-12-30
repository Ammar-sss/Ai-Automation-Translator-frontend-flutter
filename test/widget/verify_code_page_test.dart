import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/domain/entities/auth_session_entity.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/verify_code_page.dart';

import '../support/either_test_helpers.dart';
import 'localized_test_app.dart';

class _FakeAuthRepository implements AuthRepository {
  ({String email, String code, String password})? verifiedRequest;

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
  }) async => right(
    const AuthSessionEntity(
      token: 'token',
      refreshToken: 'refresh',
      expiresIn: 3600,
      refreshExpiresIn: 7200,
      user: null,
      roles: [],
    ),
  );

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
  }) async {
    verifiedRequest = (email: email, code: code, password: password);
    return rightUnit();
  }
}

class _FakeSecureStorage extends Fake implements FlutterSecureStorage {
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

void main() {
  testWidgets(
    'VerifyCodePage distributes pasted 6-digit OTP across boxes and disposes cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = _FakeAuthRepository();
      final storage = SecureStorageService(storage: _FakeSecureStorage());
      final authBloc = AuthBloc(authRepository: repo, storageService: storage);
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        LocalizedTestApp(
          home: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const VerifyCodePage(email: 'user@example.com'),
          ),
        ),
      );

      // Advance timer ticks to verify rebuilds remain stable and leak-free.
      await tester.pump(const Duration(seconds: 2));

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(6));

      // Paste full 6-digit code into the first PIN field.
      await tester.enterText(fields.at(0), '123456');
      await tester.pump();

      for (var i = 0; i < 6; i++) {
        final field = tester.widget<TextField>(fields.at(i));
        expect(field.controller?.text, equals('${i + 1}'));
      }

      expect(repo.verifiedRequest?.code, equals('123456'));
      expect(repo.verifiedRequest?.email, equals('user@example.com'));
    },
  );
}
