import 'dart:async';

import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

class FloatingAnimatedNavBar extends StatelessWidget {
  const new({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.l10n,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final items = [
      _NavItemData(
        lottieAsset: 'assets/animations/Home.json',
        label: l10n.home,
      ),
      _NavItemData(
        lottieAsset: 'assets/animations/Translate.json',
        label: l10n.translate,
      ),
      _NavItemData(
        lottieAsset: 'assets/animations/books.json',
        label: l10n.vocabulary,
      ),
    ];

    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: Container(
            height: 60,
            constraints: const BoxConstraints(maxWidth: 400),
            // Near-opaque so content scrolling underneath (extendBody) never
            // shows through the labels, but still tinted to the background.
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.navSurfaceDark.withValues(alpha: 0.94)
                  : AppColors.lightBgPrimary.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isDark
                    ? AppColors.navBorderDark
                    : AppColors.homeBorderLight,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? AppColors.navShadowDark.withValues(alpha: 0.5)
                      : AppColors.navShadowLight.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(items.length, (index) {
                  final isSelected = selectedIndex == index;
                  final item = items[index];

                  return _AnimatedNavItem(
                    isSelected: isSelected,
                    item: item,
                    onTap: () {
                      unawaited(HapticFeedback.lightImpact());
                      onItemSelected(index);
                    },
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const new({required this.lottieAsset, required this.label});

  final String lottieAsset;
  final String label;
}

class _AnimatedNavItem extends StatefulWidget {
  const new({
    required this.isSelected,
    required this.item,
    required this.onTap,
  });

  final bool isSelected;
  final _NavItemData item;
  final VoidCallback onTap;

  @override
  State<_AnimatedNavItem> createState() => _AnimatedNavItemState();
}

class _AnimatedNavItemState extends State<_AnimatedNavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    if (widget.isSelected) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(_AnimatedNavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _controller.forward(from: 0);
          widget.onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: widget.isSelected ? 18 : 12,
            vertical: 10,
          ),
          // The selected tab is the same saturated violet as the
          // word-of-the-day card, so the active destination is the one
          // loud thing in the dock.
          decoration: BoxDecoration(
            gradient: widget.isSelected
                ? const LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [AppColors.navAccentStart, AppColors.navAccentEnd],
                  )
                : null,
            borderRadius: BorderRadius.circular(19),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: AppColors.navAccentEnd.withValues(alpha: 0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Lottie.asset(
                  widget.item.lottieAsset,
                  controller: _controller,
                  delegates: LottieDelegates(
                    values: [
                      ValueDelegate.colorFilter(
                        ['**'],
                        value: ColorFilter.mode(
                          widget.isSelected
                              ? AppColors.homeHeroForeground
                              : scheme.onSurfaceVariant,
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                  onLoaded: (composition) {
                    _controller.duration = composition.duration;
                    if (widget.isSelected) {
                      _controller.value = 1;
                    }
                  },
                ),
              ),
              if (widget.isSelected) ...[
                const SizedBox(width: 8),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  child: Text(widget.item.label),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
