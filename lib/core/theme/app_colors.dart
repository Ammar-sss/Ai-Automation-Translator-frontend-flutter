import 'package:material_ui/material_ui.dart';

/// Shared color tokens organized by theme and usage across the app.
abstract final class AppColors {
  // 1. Material color schemes for the app's light and dark themes.
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primaryPurple,
    onPrimary: lightBgPrimary,
    primaryContainer: Color(0xFFE0E7FF),
    onPrimaryContainer: Color(0xFF27216E),
    secondary: Color(0xFF0F766E),
    onSecondary: lightBgPrimary,
    secondaryContainer: Color(0xFFCCFBF1),
    onSecondaryContainer: Color(0xFF134E4A),
    tertiary: Color(0xFFB45309),
    onTertiary: lightBgPrimary,
    tertiaryContainer: Color(0xFFFEF3C7),
    onTertiaryContainer: Color(0xFF78350F),
    error: Color(0xFFB3261E),
    onError: lightBgPrimary,
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: lightBgPrimary,
    onSurface: Color(0xFF1B1B1F),
    surfaceDim: Color(0xFFDAD9E0),
    surfaceBright: lightBgPrimary,
    surfaceContainerLowest: lightBgPrimary,
    surfaceContainerLow: Color(0xFFF7F6FA),
    surfaceContainer: Color(0xFFF0EFF4),
    surfaceContainerHigh: Color(0xFFEAE9F0),
    surfaceContainerHighest: Color(0xFFE4E3EA),
    onSurfaceVariant: Color(0xFF48464F),
    outline: Color(0xFF777680),
    outlineVariant: Color(0xFFC7C5D0),
    inverseSurface: Color(0xFF303036),
    onInverseSurface: Color(0xFFF4F0F7),
    inversePrimary: Color(0xFFC3C1FF),
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: primaryPurpleLight,
    onPrimary: Color(0xFF0F172A),
    primaryContainer: Color(0xFF3730A3),
    onPrimaryContainer: Color(0xFFE0E7FF),
    secondary: Color(0xFF34D399),
    onSecondary: Color(0xFF022C22),
    secondaryContainer: Color(0xFF065F46),
    onSecondaryContainer: Color(0xFFA6F4D0),
    tertiary: Color(0xFFFBBF24),
    onTertiary: Color(0xFF451A03),
    tertiaryContainer: Color(0xFF78350F),
    onTertiaryContainer: Color(0xFFFEF3C7),
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A),
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: Color(0xFFFEE2E2),
    surface: darkBgPrimary,
    onSurface: Color(0xFFF8FAFC),
    surfaceDim: Color(0xFF030106),
    surfaceBright: lightBgPrimary,
    surfaceContainerLowest: Color(0xFF0A0F1D),
    surfaceContainerLow: Color(0xFF131D31),
    surfaceContainer: Color(0xFF1E293B),
    surfaceContainerHigh: Color(0xFF2E3D59),
    surfaceContainerHighest: Color(0xFF3B4D6B),
    onSurfaceVariant: Color(0xFF94A3B8),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFF334155),
    inverseSurface: Color(0xFFF8FAFC),
    onInverseSurface: Color(0xFF070B14),
    inversePrimary: primaryPurple,
  );

  // 2. Practice-page colors that extend the shared Material color schemes.
  static const Color practiceLightBackground = Color(0xFFF6F8FA);
  static const Color practiceLightSurface = Color(0xFFFFFFFF);
  static const Color practiceLightSurfaceHigh = Color(0xFFEEF1F5);
  static const Color practiceLightStroke = Color(0x1F000000);
  static const Color practiceLightAccent = Color(0xFF7C3AED);
  static const Color practiceLightAccentLight = Color(0xFFA78BFA);
  static const Color practiceLightOnAccent = lightBgPrimary;
  static const Color practiceLightText = Color(0xFF16191D);
  static const Color practiceLightTextMuted = Color(0xFF656E7B);
  static const Color practiceLightSuccess = Color(0xFF2E7D32);
  static const Color practiceLightError = Color(0xFFD32F2F);
  static const Color practiceLightWarning = Color(0xFFE65100);

  static const Color practiceDarkBackground = Color(0xFF0F1222);
  static const Color practiceDarkSurface = Color(0xFF171B30);
  static const Color practiceDarkSurfaceHigh = Color(0xFF202542);
  static const Color practiceDarkStroke = Color(0x2694A3B8);
  static const Color practiceDarkAccent = Color(0xFF8B5CF6);
  static const Color practiceDarkAccentLight = Color(0xFFC084FC);
  static const Color practiceDarkOnAccent = lightBgPrimary;
  static const Color practiceDarkText = Color(0xFFF8FAFC);
  static const Color practiceDarkTextMuted = Color(0xFF94A3B8);
  static const Color practiceDarkSuccess = Color(0xFF34D17A);
  static const Color practiceDarkError = Color(0xFFFF4D57);
  static const Color practiceDarkWarning = Color(0xFFFFB524);

  // 3. Brand and gradient tokens used by shared navigation and dashboard UI.
  static const Color primaryPurple = Color(0xFF4F46E5);
  static const Color primaryPurpleLight = Color(0xFF818CF8);
  static const Color accentVioletStart = Color(0xFF6A47F2);
  static const Color accentVioletEnd = Color(0xFF3B1FA8);

  // 4. Dark theme backgrounds.
  /// Near black base background for dark mode (Main Shell & Synced Vocabulary)
  static const Color darkBgPrimary = Color(0xFF06030D);

  /// Deep violet transition shade for dark gradients
  static const Color darkBgDeepViolet = Color(0xFF1C0D33);

  // 5. Light theme backgrounds.
  /// Pure white base background for light mode
  static const Color lightBgPrimary = Color(0xFFFFFFFF);

  /// Soft lavender peak shade for light gradients
  static const Color lightBgLavender = Color(0xFFF6F1FF);

  // 6. Home page design tokens.
  static const Color homeHeroStart = accentVioletStart;
  static const Color homeHeroEnd = accentVioletEnd;
  static const Color homeBorderLight = Color(0xFFE6DEFA);
  static final Color homePrimaryTint = primaryPurple.withValues(alpha: 0.07);

  // 7. Navigation bar design tokens.
  static const Color navAccentStart = accentVioletStart;
  static const Color navAccentEnd = accentVioletEnd;
  static const Color navSurfaceDark = Color(0xFF120826);
  static const Color navBorderDark = Color(0x1AFFFFFF);
  static const Color navShadowDark = overlayBlack;
  static const Color navShadowLight = primaryPurple;

  // Shared overlays for illustration and brand surfaces.
  static const Color overlayBlack = Color(0xFF000000);
  static const Color homeHeroForeground = lightBgPrimary;
}
