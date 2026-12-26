import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';

class OnboardingPage extends StatefulWidget {
  const new({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding(BuildContext context) async {
    await context.read<SecureStorageService>().setOnboardingSeen();
    if (context.mounted) {
      if (GoRouter.maybeOf(context) != null) {
        context.go(AppRoutes.login);
      } else {
        Navigator.of(context).maybePop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final items = [
      OnboardingItem(
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
        icon: Icons.translate_rounded,
      ),
      OnboardingItem(
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
        icon: Icons.menu_book_rounded,
      ),
      OnboardingItem(
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
        icon: Icons.public_rounded,
      ),
    ];
    final isLast = _currentPage == items.length - 1;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(1),
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () =>
                            unawaited(_completeOnboarding(context)),
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.onSurfaceVariant,
                          minimumSize: const Size(64, 48),
                        ),
                        child: Text(
                          l10n.skip,
                          style: TextStyle(
                            fontSize: context.sp(15, min: 13, max: 17),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: items.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) =>
                          _OnboardingSlide(item: items[index]),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(6),
                      vertical: context.hp(2.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ExcludeSemantics(
                          child: Row(
                            children: List.generate(
                              items.length,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOutCubic,
                                margin: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                height: 8,
                                width: _currentPage == index ? 28 : 8,
                                decoration: BoxDecoration(
                                  color: _currentPage == index
                                      ? scheme.primary
                                      : scheme.primary.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (!isLast) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOutCubic,
                              );
                            } else {
                              unawaited(_completeOnboarding(context));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: heroStart,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: const Size(132, 52),
                            padding: const EdgeInsets.symmetric(horizontal: 28),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            isLast ? l10n.getStarted : l10n.next,
                            style: TextStyle(
                              fontSize: context.sp(15, min: 14, max: 17),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const new({required this.item});

  final OnboardingItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tile = context.sp(120, min: 100, max: 160);
    final stage = tile * 1.8;

    return Center(
      // Scrolls instead of overflowing in landscape or with large text.
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: stage,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _Ring(size: stage, color: scheme.primary, alpha: 0.10),
                    _Ring(
                      size: stage * 0.78,
                      color: scheme.primary,
                      alpha: 0.18,
                    ),
                    Container(
                      width: tile,
                      height: tile,
                      decoration: BoxDecoration(
                        gradient: heroGradient,
                        borderRadius: BorderRadius.circular(tile * 0.3),
                        boxShadow: [
                          BoxShadow(
                            color: heroEnd.withValues(alpha: 0.45),
                            blurRadius: 32,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Icon(
                        item.icon,
                        size: tile * 0.46,
                        color: Colors.white,
                      ),
                    ),
                    // Two scripts, the app's core idea, sitting on the ring.
                    const PositionedDirectional(
                      top: 10,
                      start: 6,
                      child: _Glyph('A'),
                    ),
                    const PositionedDirectional(
                      bottom: 10,
                      end: 6,
                      child: _Glyph('ع'),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: context.hp(4)),
            Semantics(
              header: true,
              child: Text(
                item.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(27, min: 22, max: 32),
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ),
            SizedBox(height: context.hp(1.5)),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(15, min: 13, max: 17),
                color: scheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const new({required this.size, required this.color, required this.alpha});

  final double size;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: alpha), width: 1.5),
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const new(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      // Opaque so the ring behind does not cross the letter.
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: menuFill(context),
        border: Border.all(color: panelBorder(context)),
      ),
      child: Text(
        letter,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class OnboardingItem {
  new({required this.title, required this.description, required this.icon});

  final String title;
  final String description;
  final IconData icon;
}
