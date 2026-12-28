import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/theme/app_colors.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/core/widgets/account_drawer.dart';
import 'package:smart_translator_test/core/widgets/floating_animated_nav_bar.dart';
import 'package:smart_translator_test/core/widgets/offline_banner.dart';
import 'package:smart_translator_test/core/widgets/server_status_indicator.dart';
import 'package:smart_translator_test/features/home/presentation/controller/home_cubit.dart';
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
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
    _loadAuthenticatedData();
  }

  void _loadAuthenticatedData() {
    final userCubit = context.read<UserCubit>();
    unawaited(userCubit.getProfile());
    unawaited(context.read<VocabularyCubit>().getAllTerms());
    unawaited(context.read<FolderCubit>().loadFolders());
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
          _loadAuthenticatedData();
        } else if (authState is AuthUnAuthenticated) {
          context.read<UserCubit>().reset();
          context.read<VocabularyCubit>().reset();
          context.read<FolderCubit>().reset();
          context.read<TranslateCubit>().reset();
          try {
            context.read<FolderTermsCubit>().reset();
          } on Object catch (_) {}
          try {
            context.read<PracticeStreakService>().reset();
          } on Object catch (_) {}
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
                    padding: const EdgeInsetsDirectional.only(end: 16),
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
                        child: const UserAvatar(radius: 17),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          endDrawer: RepaintBoundary(
            child: AccountDrawer(
              onProfile: _openProfile,
              onSettings: _openSettings,
              onLogout: _confirmLogout,
              onVocabularySynced: _onVocabularySynced,
            ),
          ),
          body: RepaintBoundary(child: OfflineBanner(child: shell)),
          bottomNavigationBar: FloatingAnimatedNavBar(
            selectedIndex: shell.currentIndex,
            l10n: l10n,
            onItemSelected: (index) {
              shell.goBranch(
                index,
                initialLocation: index == shell.currentIndex,
              );
              if (index == 0) {
                unawaited(context.read<HomeCubit>().loadDashboardData());
              }
            },
          ),
        ),
      ),
    );
  }
}
