import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/login_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/register_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/reset_password_page.dart';

import 'localized_test_app.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockFlutterSecureStorage extends Mock implements FlutterSecureStorage;

class _MockServerHealthService extends Mock implements ServerHealthService;

void main() {
  testWidgets('auth forms localize labels and validation in Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final authBloc = AuthBloc(
      authRepository: _MockAuthRepository(),
      storageService: SecureStorageService(
        storage: _MockFlutterSecureStorage(),
      ),
    );
    final networkCubit = NetworkCubit();
    final healthService = _MockServerHealthService();
    when(
      () => healthService.isServerAlive(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => true);
    final serverHealthCubit = ServerHealthCubit(
      service: healthService,
      networkCubit: networkCubit,
    );
    addTearDown(() async {
      await serverHealthCubit.close();
      await authBloc.close();
      await networkCubit.close();
    });

    Widget localizedPage(Widget page) => LocalizedTestApp(
      locale: const Locale('ar'),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<NetworkCubit>.value(value: networkCubit),
          BlocProvider<ServerHealthCubit>.value(value: serverHealthCubit),
        ],
        child: page,
      ),
    );

    await tester.pumpWidget(localizedPage(const LoginPage()));
    expect(find.text('مرحباً بعودتك!'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pump();
    expect(find.text('يرجى إدخال بريدك الإلكتروني'), findsOneWidget);
    expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);

    await tester.pumpWidget(localizedPage(const RegisterPage()));
    expect(find.text('سجّل للبدء باستخدام المترجم الذكي'), findsOneWidget);
    expect(find.text('الاسم الكامل'), findsOneWidget);
    await tester.tap(find.text('إنشاء حساب').last);
    await tester.pump();
    expect(find.text('يرجى إدخال اسمك الكامل'), findsOneWidget);
    expect(find.text('يرجى إنشاء كلمة مرور'), findsOneWidget);
    expect(find.text('يرجى تأكيد كلمة المرور'), findsOneWidget);

    await tester.pumpWidget(localizedPage(const ForgotPasswordPage()));
    expect(find.text('نسيت كلمة المرور'), findsOneWidget);
    expect(find.text('إرسال رمز إعادة التعيين'), findsOneWidget);
    await tester.tap(find.text('إرسال رمز إعادة التعيين'));
    await tester.pump();
    expect(find.text('يرجى إدخال بريدك الإلكتروني'), findsOneWidget);

    await tester.pumpWidget(localizedPage(const ResetPasswordPage()));
    expect(find.text('رمز إعادة التعيين'), findsOneWidget);
    expect(find.text('كلمة المرور الجديدة'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(2), 'short');
    await tester.enterText(find.byType(TextFormField).at(3), 'short');
    await tester.tap(find.text('إعادة تعيين كلمة المرور').last);
    await tester.pump();
    expect(find.text('يرجى إدخال بريدك الإلكتروني'), findsOneWidget);
    expect(
      find.text('يرجى إدخال رمز إعادة التعيين المكوّن من 6 أرقام'),
      findsOneWidget,
    );
    expect(find.text('يجب ألا تقل كلمة المرور عن 8 أحرف'), findsOneWidget);
  });
}
