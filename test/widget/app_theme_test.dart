import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';
import 'package:smart_translator_test/features/practice/presentation/theme/practice_theme.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';

void main() {
  testWidgets('light theme uses layered surfaces and readable text', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('Theme test')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => LocaleCubit()),
        ],
        child: MyApp(router: router),
      ),
    );

    final theme = Theme.of(tester.element(find.text('Theme test')));
    final scheme = theme.colorScheme;

    expect(theme.brightness, Brightness.light);
    expect(
      scheme.surfaceContainerLow.computeLuminance(),
      greaterThan(scheme.surfaceContainer.computeLuminance()),
    );
    expect(
      scheme.surfaceContainer.computeLuminance(),
      greaterThan(scheme.surfaceContainerHigh.computeLuminance()),
    );
    expect(
      scheme.surfaceContainerHigh.computeLuminance(),
      greaterThan(scheme.surfaceContainerHighest.computeLuminance()),
    );
    expect(
      _contrastRatio(scheme.onSurface, scheme.surface),
      greaterThanOrEqualTo(7),
    );
    expect(
      _contrastRatio(scheme.onSurfaceVariant, scheme.surfaceContainerLow),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrastRatio(scheme.onPrimary, scheme.primary),
      greaterThanOrEqualTo(4.5),
    );
    expect(scheme.primary, AppColors.lightColorScheme.primary);
    expect(PracticePalette.light.orange, AppColors.practiceLightAccent);
    expect(PracticePalette.dark.green, AppColors.practiceDarkSuccess);
  });

  testWidgets('dark theme uses the shared dark color scheme', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: Text('Dark theme test')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(initialThemeMode: ThemeMode.dark),
          ),
          BlocProvider(create: (_) => LocaleCubit()),
        ],
        child: MyApp(router: router),
      ),
    );

    final theme = Theme.of(tester.element(find.text('Dark theme test')));
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, AppColors.darkColorScheme.primary);
    expect(theme.colorScheme.surface, AppColors.darkColorScheme.surface);
  });
}

double _contrastRatio(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = firstLuminance > secondLuminance
      ? firstLuminance
      : secondLuminance;
  final darker = firstLuminance > secondLuminance
      ? secondLuminance
      : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
