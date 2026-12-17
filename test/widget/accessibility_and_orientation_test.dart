import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/pages/setting_page.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

class MockSecureStorageService extends Mock implements SecureStorageService {}

class MockThemeCubit extends Mock implements ThemeCubit {}

void main() {
  late MockSecureStorageService mockStorage;
  late MockThemeCubit mockThemeCubit;
  late LocaleCubit localeCubit;

  setUp(() {
    mockStorage = MockSecureStorageService();
    mockThemeCubit = MockThemeCubit();
    localeCubit = LocaleCubit(storageService: mockStorage);

    when(() => mockThemeCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockThemeCubit.state)
        .thenReturn(const ThemeLoaded(themeMode: ThemeMode.light));
    when(() => mockStorage.getLocale()).thenAnswer((_) async => 'en');
    when(() => mockStorage.saveLocale(any())).thenAnswer((_) async {});
  });

  testWidgets(
    'SettingPage renders correctly at textScaleFactor 1.5x and 2.0x in portrait and landscape',
    (tester) async {
      // Test at 1.5x text scale factor
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
              BlocProvider<LocaleCubit>.value(value: localeCubit),
            ],
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
              child: const SettingPage(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      // Test at 2.0x text scale factor in landscape orientation
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
              BlocProvider<LocaleCubit>.value(value: localeCubit),
            ],
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(960, 540),
                textScaler: TextScaler.linear(2.0),
              ),
              child: const SettingPage(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    },
  );
}
