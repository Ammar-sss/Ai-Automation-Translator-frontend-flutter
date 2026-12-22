import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';

class PracticePalette {
  const new({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.stroke,
    required this.orange,
    required this.orangeLight,
    required this.onAccent,
    required this.text,
    required this.textDim,
    required this.green,
    required this.red,
    required this.amber,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceHigh;
  final Color stroke;
  final Color orange;
  final Color orangeLight;
  final Color onAccent;
  final Color text;
  final Color textDim;
  final Color green;
  final Color red;
  final Color amber;

  static const light = PracticePalette(
    isDark: false,
    bg: AppColors.practiceLightBackground,
    surface: AppColors.practiceLightSurface,
    surfaceHigh: AppColors.practiceLightSurfaceHigh,
    stroke: AppColors.practiceLightStroke,
    orange: AppColors.practiceLightAccent,
    orangeLight: AppColors.practiceLightAccentLight,
    onAccent: AppColors.practiceLightOnAccent,
    text: AppColors.practiceLightText,
    textDim: AppColors.practiceLightTextMuted,
    green: AppColors.practiceLightSuccess,
    red: AppColors.practiceLightError,
    amber: AppColors.practiceLightWarning,
  );

  static const dark = PracticePalette(
    isDark: true,
    bg: AppColors.practiceDarkBackground,
    surface: AppColors.practiceDarkSurface,
    surfaceHigh: AppColors.practiceDarkSurfaceHigh,
    stroke: AppColors.practiceDarkStroke,
    orange: AppColors.practiceDarkAccent,
    orangeLight: AppColors.practiceDarkAccentLight,
    onAccent: AppColors.practiceDarkOnAccent,
    text: AppColors.practiceDarkText,
    textDim: AppColors.practiceDarkTextMuted,
    green: AppColors.practiceDarkSuccess,
    red: AppColors.practiceDarkError,
    amber: AppColors.practiceDarkWarning,
  );

  static PracticePalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? dark : light;
  }
}

abstract final class PracticeText {
  static TextStyle label(PracticePalette p) => TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    color: p.textDim,
  );

  static TextStyle labelAccent(PracticePalette p) => TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.1,
    color: p.orange,
  );

  static TextStyle title(PracticePalette p) => TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: p.text,
  );

  static TextStyle strong(PracticePalette p) =>
      TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text);

  static TextStyle body(PracticePalette p) =>
      TextStyle(fontSize: 13.5, height: 1.45, color: p.textDim);
}

ThemeData buildPracticeTheme({bool isDark = true}) {
  final p = isDark ? PracticePalette.dark : PracticePalette.light;
  final colorScheme = isDark
      ? AppColors.darkColorScheme
      : AppColors.lightColorScheme;
  return ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: p.bg,
    colorScheme: colorScheme,
    splashColor: p.orange.withValues(alpha: 0.08),
    highlightColor: Colors.transparent,
  );
}
