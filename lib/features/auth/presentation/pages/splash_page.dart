import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';

class SplashPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _tileSize = 96.0;

  /// Must match `color` in flutter_native_splash.yaml.
  static const _nativeColor = Color(0xFF0F0820);

  /// Deep violet with a hint of the brand purple, for the top of the page.
  static final Color _topColor = Color.alphaBlend(
    AppColors.primaryPurple.withValues(alpha: 0.15),
    AppColors.darkBgDeepViolet,
  );

  /// Drives the background fade and the loading bar.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
    // Keep the timing when the system turns animations off.
    animationBehavior: AnimationBehavior.preserve,
  );

  late final Animation<double> _entrance = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.3, curve: Curves.easeOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      // Leaves when BOTH the animation and the startup work are done.
      await Future.wait([_controller.forward().orCancel, _initialize()]);
    } on TickerCanceled {
      return; // The page was closed early.
    }
    if (mounted) context.go(AppRoutes.home);
  }

  /// Put real startup work here (settings, database, auth).
  Future<void> _initialize() async {}

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _nativeColor,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Fades in over the flat native color, so there is no jump.
            FadeTransition(
              opacity: _entrance,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_topColor, AppColors.darkBgPrimary],
                    stops: const [0, 0.7],
                  ),
                ),
              ),
            ),
            Center(child: _buildLogo(reduceMotion)),
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + 48,
              child: Center(child: _buildLoadingBar()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(bool reduceMotion) {
    return Container(
      width: _tileSize,
      height: _tileSize,
      decoration: BoxDecoration(
        color: AppColors.primaryPurple,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Lottie.asset(
        'assets/animations/Translate.json',
        animate: !reduceMotion,
        // Same still image as the native splash until the Lottie has loaded.
        frameBuilder: (context, child, composition) => composition == null
            ? OverflowBox(
                maxWidth: 288,
                maxHeight: 288,
                child: Image.asset('assets/images/splash_logo.png'),
              )
            // The animation is drawn in black; tint it white.
            : ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  AppColors.homeHeroForeground,
                  BlendMode.srcIn,
                ),
                child: child,
              ),
      ),
    );
  }

  Widget _buildLoadingBar() {
    return SizedBox(
      width: 160,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => LinearProgressIndicator(
          value: Curves.easeInOut.transform(_controller.value),
          minHeight: 5,
          borderRadius: BorderRadius.circular(5),
          color: AppColors.primaryPurpleLight,
          backgroundColor: AppColors.darkColorScheme.outlineVariant,
          semanticsLabel: 'Loading',
        ),
      ),
    );
  }
}
