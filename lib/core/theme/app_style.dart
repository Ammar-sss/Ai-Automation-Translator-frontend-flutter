import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';

/// Shared visual styles, surface functions, and route backgrounds across the app.
const Color heroStart = AppColors.accentVioletStart;
const Color heroEnd = AppColors.accentVioletEnd;

const LinearGradient heroGradient = LinearGradient(
  begin: AlignmentDirectional.topStart,
  end: AlignmentDirectional.bottomEnd,
  colors: [heroStart, heroEnd],
);

/// Buttons that sit on top of [heroGradient].
final ButtonStyle onHeroButtonStyle = IconButton.styleFrom(
  backgroundColor: Colors.white.withValues(alpha: 0.18),
  foregroundColor: Colors.white,
);

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Surface fill color for cards, panels, and input fields.
Color panelFill(BuildContext context) =>
    Colors.white.withValues(alpha: _isDark(context) ? 0.05 : 0.85);

/// Surface border color for cards, panels, and input fields.
Color panelBorder(BuildContext context) => _isDark(context)
    ? Colors.white.withValues(alpha: 0.09)
    : AppColors.homeBorderLight;

/// Opaque surface background for dropdown menus and pickers.
Color menuFill(BuildContext context) =>
    _isDark(context) ? AppColors.navSurfaceDark : Colors.white;

/// Standard decoration for floating panels and cards.
BoxDecoration panelDecoration(BuildContext context, {double radius = 22}) =>
    BoxDecoration(
      color: panelFill(context),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: panelBorder(context)),
    );

/// Outline for a `Material` panel, ensuring ink ripples stay visible.
ShapeBorder panelShape(BuildContext context, {double radius = 18}) =>
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: panelBorder(context)),
    );

/// Page background for routes pushed above the main shell.
class AppBackground extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [
                    AppColors.darkBgPrimary,
                    AppColors.darkBgDeepViolet,
                    AppColors.darkBgPrimary,
                  ]
                : const [
                    AppColors.lightBgPrimary,
                    AppColors.lightBgLavender,
                    AppColors.lightBgPrimary,
                  ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Styles dialogs, sheets, menus, input fields and FABs once, for every screen.
ThemeData applyAppStyle(ThemeData base) {
  final surface = base.brightness == Brightness.dark
      ? AppColors.navSurfaceDark
      : Colors.white;

  final isDark = base.brightness == Brightness.dark;
  final field = OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(
      color: isDark
          ? Colors.white.withValues(alpha: 0.09)
          : AppColors.homeBorderLight,
    ),
  );

  return base.copyWith(
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      fillColor: Colors.white.withValues(alpha: isDark ? 0.05 : 0.85),
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(
        borderSide: BorderSide(color: base.colorScheme.primary, width: 1.8),
      ),
      errorBorder: field.copyWith(
        borderSide: BorderSide(color: base.colorScheme.error, width: 1.5),
      ),
      focusedErrorBorder: field.copyWith(
        borderSide: BorderSide(color: base.colorScheme.error, width: 1.8),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: heroStart,
      foregroundColor: Colors.white,
      shape: StadiumBorder(),
    ),
  );
}
