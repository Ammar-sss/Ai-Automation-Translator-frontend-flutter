import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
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
            content: Text(
              l10n.logOutMessage,
            ),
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
      child: Scaffold(
        drawerEdgeDragWidth: 32,
        drawerScrimColor: Colors.black.withValues(alpha: 0.38),
        appBar: AppBar(
          centerTitle: false,
          scrolledUnderElevation: 0,
          title: Text(
            _titleFor(shell.currentIndex, l10n),
            style: TextStyle(
              fontSize: context.sp(22, min: 20, max: 26),
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            const ServerStatusIndicator(),
            SizedBox(width: context.wp(3)),
            Builder(
              builder: (context) => Tooltip(
                message: context.l10n.account,
                child: InkResponse(
                  radius: 24,
                  onTap: () => Scaffold.of(context).openEndDrawer(),
                  child: const _UserAvatar(radius: 18),
                ),
              ),
            ),
            const SizedBox(width: 16),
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
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            if (index == 0) {
              context.read<VocabularyCubit>().getAllTerms();
              context.read<FolderCubit>().loadFolders();
            }
            shell.goBranch(index, initialLocation: index == shell.currentIndex);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.translate_outlined),
              selectedIcon: const Icon(Icons.translate_rounded),
              label: l10n.translate,
            ),
            NavigationDestination(
              icon: const Icon(Icons.book_outlined),
              selectedIcon: const Icon(Icons.book_rounded),
              label: l10n.vocabulary,
            ),
          ],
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
