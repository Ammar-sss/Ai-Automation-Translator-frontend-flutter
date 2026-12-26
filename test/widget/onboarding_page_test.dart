import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/onboarding/presentation/pages/onboarding_page.dart';

import 'localized_test_app.dart';

class _FakeSecureStorageService extends SecureStorageService {
  bool onboardingSeen = false;

  @override
  Future<void> setOnboardingSeen() async {
    onboardingSeen = true;
  }
}

void main() {
  testWidgets('OnboardingPage renders and navigates pages correctly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const LocalizedTestApp(home: OnboardingPage()));

    // Verify first onboarding page content
    expect(find.text('Instant Translation'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // Tap Next to go to second page
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Verify second onboarding page content
    expect(find.text('Smart Vocabulary'), findsOneWidget);

    // Tap Next again to go to third page
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Verify third onboarding page content
    expect(find.text('Learn & Connect'), findsOneWidget);
  });

  testWidgets('completion marks onboarding seen using injected storage', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final storage = _FakeSecureStorageService();

    await tester.pumpWidget(
      RepositoryProvider<SecureStorageService>.value(
        value: storage,
        child: const LocalizedTestApp(home: OnboardingPage()),
      ),
    );

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(storage.onboardingSeen, isTrue);
  });
}
