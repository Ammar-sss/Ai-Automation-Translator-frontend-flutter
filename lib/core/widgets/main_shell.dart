import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/core/widgets/offline_banner.dart';
import 'package:smart_translator_test/core/widgets/server_status_indicator.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

import '../../features/auth/presentation/controller/auth_bloc.dart';
import '../../features/user/presentation/controller/user_cubit.dart';

class MainShell extends StatefulWidget {
  const new({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  void initState() {
    super.initState();
    _fetchProfileIfNeeded();
  }

  void _fetchProfileIfNeeded() {
    final userCubit = context.read<UserCubit>();
    userCubit.getProfile(forceRefresh: true);
    context.read<VocabularyCubit>().getAllTerms();
  }

  String _titleFor(int index, AppLocalizations l10n) => switch (index) {
    0 => l10n.home,
    1 => l10n.translate,
    2 => l10n.vocabulary,
    _ => l10n.appTitle,
  };

  /// Closes the drawer, then runs [action] with the shell's own context
  /// (the drawer's context is gone once it closes).
  void _closeDrawerThen(VoidCallback action) {
    Navigator.pop(context);
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) action();
    });
  }

  void _openProfile() =>
      _closeDrawerThen(() => context.push(AppRoutes.profile));

  void _openSettings() =>
      _closeDrawerThen(() => context.push(AppRoutes.setting));

  void _onVocabularySynced() =>
      _closeDrawerThen(() => context.push(AppRoutes.vocabularySynced));

  void _confirmLogout() {
    _closeDrawerThen(() {
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final scheme = Theme.of(dialogContext).colorScheme;
          final l10n = dialogContext.l10n;
          return AlertDialog(
            icon: Icon(Icons.logout_rounded, color: scheme.error),
            title: Text(l10n.logOutTitle),
            content: Text(l10n.logOutMessage),
            actionsAlignment: MainAxisAlignment.end,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  context.read<AuthBloc>().add(AuthLogoutRequested());
                },
                child: Text(l10n.logOut),
              ),
            ],
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final backgroundRampGradient = LinearGradient(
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
    );

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (authState is AuthAuthenticated) {
          _fetchProfileIfNeeded();
        } else if (authState is AuthUnAuthenticated) {
          context.read<UserCubit>().reset();
          context.read<VocabularyCubit>().reset();
          context.read<FolderCubit>().reset();
        }
      },
      child: Container(
        decoration: BoxDecoration(gradient: backgroundRampGradient),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          drawerEdgeDragWidth: 32,
          drawerScrimColor: AppColors.overlayBlack.withValues(alpha: 0.38),
          appBar: AppBar(
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
            ),
            centerTitle: false,
            elevation: 0,
            scrolledUnderElevation: 2,
            surfaceTintColor: scheme.primary,
            backgroundColor: Colors.transparent,
            titleSpacing: 20,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.translate_rounded,
                    size: 20,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    _titleFor(shell.currentIndex, l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(22, min: 20, max: 26),
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              const ServerStatusIndicator(),
              const SizedBox(width: 12),
              Builder(
                builder: (context) => Tooltip(
                  message: context.l10n.account,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: InkResponse(
                      radius: 24,
                      onTap: () => Scaffold.of(context).openEndDrawer(),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: const _UserAvatar(radius: 17),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          endDrawer: RepaintBoundary(
            child: _AccountDrawer(
              onProfile: _openProfile,
              onSettings: _openSettings,
              onLogout: _confirmLogout,
              onVocabularySynced: _onVocabularySynced,
            ),
          ),
          body: RepaintBoundary(child: OfflineBanner(child: shell)),
          bottomNavigationBar: _FloatingAnimatedNavBar(
            selectedIndex: shell.currentIndex,
            l10n: l10n,
            onItemSelected: (index) {
              if (index == 0) {
                context.read<VocabularyCubit>().getAllTerms();
                context.read<FolderCubit>().loadFolders();
              }
              shell.goBranch(
                index,
                initialLocation: index == shell.currentIndex,
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Avatar (rebuilds only when the user changes)
// ---------------------------------------------------------------------------

class _UserAvatar extends StatelessWidget {
  const new({required this.radius});
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<UserCubit, UserState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final username = state is UserLoaded ? state.user.username : '';
        return CircleAvatar(
          radius: radius,
          backgroundColor: scheme.primaryContainer,
          child: Text(
            username.isNotEmpty
                ? username[0].toUpperCase()
                : context.l10n.userFallback.substring(0, 1).toUpperCase(),
            style: TextStyle(
              fontSize: radius * 0.95,
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer,
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Drawer
// ---------------------------------------------------------------------------

class _AccountDrawer extends StatelessWidget {
  const new({
    required this.onProfile,
    required this.onSettings,
    required this.onLogout,
    required this.onVocabularySynced,
  });

  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback onVocabularySynced;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Drawer(
      elevation: 0,
      backgroundColor: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          start: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              BlocBuilder<UserCubit, UserState>(
                buildWhen: (previous, current) => previous != current,
                builder: (context, state) {
                  final user = state is UserLoaded ? state.user : null;
                  return InkWell(
                    onTap: onProfile,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                      child: Row(
                        children: [
                          const _UserAvatar(radius: 28),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.username ?? l10n.userFallback,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.email ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: scheme.outline,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              const SizedBox(height: 8),

              _DrawerItem(
                icon: Icons.person_outline_rounded,
                label: l10n.profile,
                onTap: onProfile,
              ),
              _DrawerItem(
                icon: Icons.cloud_done_outlined,
                label: l10n.syncedVocabulary,
                onTap: onVocabularySynced,
              ),
              _DrawerItem(
                icon: Icons.settings_outlined,
                label: l10n.settings,
                onTap: onSettings,
              ),
              const Spacer(),
              const Divider(height: 1),
              const SizedBox(height: 8),
              _DrawerItem(
                icon: Icons.logout_rounded,
                label: l10n.logOut,
                color: scheme.error,
                onTap: onLogout,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, color: color),
        title: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w500),
        ),
        onTap: onTap,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Floating Animated Nav Dock with Lottie Icons
// ---------------------------------------------------------------------------

class _FloatingAnimatedNavBar extends StatelessWidget {
  const new({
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
                      HapticFeedback.lightImpact();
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
