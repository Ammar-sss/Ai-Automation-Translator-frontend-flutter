import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';

void main() {
  group('ThemeCubit Tests', () {
    test('initial state is ThemeLoaded with ThemeMode.light', () async {
      final themeCubit = ThemeCubit();
      expect(themeCubit.state.themeMode, ThemeMode.light);
      expect(themeCubit.isDarkTheme(), isFalse);
      await themeCubit.close();
    });

    test('toggleTheme toggles between light and dark modes', () async {
      final themeCubit = ThemeCubit();
      await themeCubit.toggleTheme(true);
      expect(themeCubit.state.themeMode, ThemeMode.dark);
      expect(themeCubit.isDarkTheme(), isTrue);

      await themeCubit.toggleTheme(false);
      expect(themeCubit.state.themeMode, ThemeMode.light);
      expect(themeCubit.isDarkTheme(), isFalse);
      await themeCubit.close();
    });
  });
}
