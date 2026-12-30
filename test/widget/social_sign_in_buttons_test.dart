import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/domain/entities/auth_session_entity.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/social_sign_in_buttons.dart';

import 'localized_test_app.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockSecureStorageService extends Mock implements SecureStorageService;

Future<void> _pumpSocialButtons(WidgetTester tester, AuthBloc bloc) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.android;
  try {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: BlocProvider<AuthBloc>.value(
          value: bloc,
          child: const SocialSignInButtons(),
        ),
      ),
    );
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockAuthRepository authRepository;
  late AuthBloc authBloc;

  setUp(() {
    authRepository = _MockAuthRepository();
    authBloc = AuthBloc(
      authRepository: authRepository,
      storageService: _MockSecureStorageService(),
    );
  });

  testWidgets('shows Google sign-in on Android', (tester) async {
    await _pumpSocialButtons(tester, authBloc);

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('Apple'), findsNothing);
  });

  testWidgets('Google button dispatches the social-login event', (
    tester,
  ) async {
    when(() => authRepository.socialLogin(provider: 'google')).thenAnswer(
      (_) async => const Left<AppFailure, AuthSessionEntity>(
        AppFailure('Cancelled', errorCode: 'SOCIAL_SIGN_IN_CANCELLED'),
      ),
    );
    await _pumpSocialButtons(tester, authBloc);

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    verify(() => authRepository.socialLogin(provider: 'google')).called(1);
  });
}
