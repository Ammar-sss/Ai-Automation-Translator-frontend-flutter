import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/models/login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/login_response.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/models/register_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/verify_code_page.dart';

import 'localized_test_app.dart';

class _FakeAuthRepository implements AuthRepository {
  VerifyCodeRequest? verifiedRequest;

  @override
  Future<void> clearLocalData() async {}

  @override
  Future<void> deleteMyAccount() async {}

  @override
  Future<LoginResponse> login(LoginRequest request) async => LoginResponse(
    token: 'token',
    refreshToken: 'refresh',
    expiresIn: 3600,
    refreshExpiresIn: 7200,
    user: null,
    roles: [],
  );

  @override
  Future<void> logout(RefreshTokenRequest request) async {}

  @override
  Future<LoginResponse> refreshToken(RefreshTokenRequest request) async =>
      LoginResponse(
        token: 'token2',
        refreshToken: 'refresh2',
        expiresIn: 3600,
        refreshExpiresIn: 7200,
        user: null,
        roles: [],
      );

  @override
  Future<void> register(RegisterRequest request) async {}

  @override
  Future<void> resendCode(ResendCodeRequest request) async {}

  @override
  Future<void> verifyCode(VerifyCodeRequest request) async {
    verifiedRequest = request;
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
