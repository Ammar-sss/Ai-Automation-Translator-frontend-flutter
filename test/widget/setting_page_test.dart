import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/pages/setting_page.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

void main() {
  late LocaleCubit localeCubit;
  late ThemeCubit themeCubit;

  setUp(() {
    localeCubit = LocaleCubit();
    themeCubit = ThemeCubit();
  });

  tearDown(() async {
    await localeCubit.close();
    await themeCubit.close();
  });

  Widget buildSettingApp() {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: localeCubit),
        BlocProvider.value(value: themeCubit),
      ],
      child: BlocBuilder<LocaleCubit, LocaleState>(
        builder: (context, state) {
          return MaterialApp(
            locale: state.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingPage(),
          );
        },
      ),
    );
  }

  testWidgets(
    'SettingPage renders localized settings items and changes locale',
    (tester) async {
      await tester.pumpWidget(buildSettingApp());
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Preferences'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);

      // Tap language setting tile
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();

      expect(find.text('Select language'), findsOneWidget);

      // Pick Spanish
      await tester.tap(find.text('Spanish'));
      await tester.pumpAndSettle();

      expect(localeCubit.state.locale.languageCode, equals('es'));
      expect(find.text('Ajustes'), findsOneWidget);
    },
  );
}
