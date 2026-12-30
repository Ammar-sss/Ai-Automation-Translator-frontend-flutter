import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/core/widgets/setting_group.dart';
import 'package:smart_translator_test/core/widgets/setting_switch.dart';
import 'package:smart_translator_test/core/widgets/setting_tile.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/change_password_sheet.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/edit_profile_sheet.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/profile_header.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

import '../../../setting/presentation/controller/theme_cubit.dart';
import '../controller/user_cubit.dart';

class ProfilePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Timer? _deleteAccountTimer;

  @override
  void initState() {
    super.initState();
    // Fetch latest profile status and vocabulary terms when ProfilePage opens
    unawaited(context.read<UserCubit>().getProfile());
    unawaited(context.read<VocabularyCubit>().getAllTerms());
  }

  // ----- actions -----------------------------------------------------------

  Future<void> _editProfile(String name, String email) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => EditProfileSheet(name: name),
    );
    if (saved == true && mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(context.l10n.profileUpdated),
          ),
        );
    }
  }

  Future<void> _changePassword() async {
    final messenger = ScaffoldMessenger.of(context);
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const ChangePasswordSheet(),
    );
    if (changed == true && mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(context.l10n.profilePasswordChanged),
          ),
        );
    }
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
          icon: const Icon(Icons.help_outline_rounded),
          title: Text(l10n.helpAndSupport),
          content: Text(l10n.helpSupportMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.ok),
            ),
          ],
        );
      },
    );
  }

  void _showPrivacy() {
    final l10n = context.l10n;
    showAboutDialog(
      context: context,
      applicationName: l10n.appTitle,
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.translate_rounded, size: 48),
      children: [Text(l10n.privacyPolicyMessage)],
    );
  }

  void _confirmLogout() {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.logout_rounded, color: scheme.error),
          title: Text(l10n.logOutTitle),
          content: Text(l10n.logOutMessage),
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
  }

  void _confirmDeleteAccount() {
    final l10n = context.l10n;
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    unawaited(
      showDialog<String>(
        context: context,
        builder: (dialogContext) {
          final scheme = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            icon: Icon(Icons.delete_forever_rounded, color: scheme.error),
            title: Text(l10n.deleteAccountTitle),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.deleteAccountMessage),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password to confirm',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (val) => (val == null || val.isEmpty)
                        ? 'Please enter your password'
                        : null,
                  ),
                ],
              ),
            ),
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
                  if (formKey.currentState?.validate() == true) {
                    Navigator.pop(dialogContext, passwordController.text);
                  }
                },
                child: Text(l10n.deleteAccount),
              ),
            ],
          );
        },
      ).then<void>((password) {
        passwordController.dispose();
        if (password != null && password.isNotEmpty && mounted) {
          _scheduleAccountDeletion(password);
        }
      }),
    );
  }

  void _scheduleAccountDeletion(String password) {
    const duration = Duration(seconds: 5);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    _deleteAccountTimer?.cancel();

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: duration,
          backgroundColor: scheme.inverseSurface,
          elevation: 6,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.error.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: scheme.errorContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.deleteAccountUndoMessage,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onInverseSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _undoAccountDeletion,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.inversePrimary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: const Size(64, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          l10n.undo,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 1, end: 0),
                  duration: duration,
                  builder: (context, remaining, _) => LinearProgressIndicator(
                    value: remaining,
                    minHeight: 3.5,
                    backgroundColor: scheme.onInverseSurface.withValues(
                      alpha: 0.12,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.error),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

    _deleteAccountTimer = Timer(duration, () {
      _deleteAccountTimer = null;
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      context.read<AuthBloc>().add(
        AuthDeleteMyAccountRequested(password: password),
      );
    });
  }

  void _undoAccountDeletion() {
    _deleteAccountTimer?.cancel();
    _deleteAccountTimer = null;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(context.l10n.accountDeletionCancelled),
        ),
      );
  }

  @override
  void dispose() {
    _deleteAccountTimer?.cancel();
    super.dispose();
  }

  // ----- build -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAccountDeletionFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                content: Text(state.message),
              ),
            );
        } else if (state is AuthSocialLinkFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                content: Text(state.message),
              ),
            );
        } else if (state is AuthAuthenticated) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                content: Text(context.l10n.authSocialLinked),
              ),
            );
        }
      },
      listenWhen: (previous, current) =>
          current is AuthAccountDeletionFailure ||
          current is AuthSocialLinkFailure ||
          (previous is AuthSocialLinking && current is AuthAuthenticated),
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
            ),
            backgroundColor: Colors.transparent,
            title: Text(
              l10n.profile,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            scrolledUnderElevation: 0,
            actions: [
              IconButton(
                tooltip: l10n.notifications,
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text(l10n.noNewNotifications),
                      ),
                    );
                },
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: BlocBuilder<UserCubit, UserState>(
            builder: (context, userState) {
              final isUserLoading =
                  userState is UserLoading || userState is UserInitial;
              final user = userState is UserLoaded ? userState.user : null;
              final username =
                  user?.username ??
                  (isUserLoading ? l10n.loadingUsername : l10n.userFallback);
              final email =
                  user?.email ?? (isUserLoading ? 'user@placeholder.com' : '');
              final isEnabled = user?.enabled ?? true;

              return BlocBuilder<VocabularyCubit, VocabularyState>(
                builder: (context, vocabState) {
                  final isVocabLoading =
                      vocabState is VocabularyLoading ||
                      vocabState is VocabularyInitial;
                  final isLoading = isUserLoading || isVocabLoading;

                  final termsCount = vocabState is VocabularyLoaded
                      ? l10n.termCount(vocabState.terms.length)
                      : (isVocabLoading ? '---' : l10n.termCount(0));

                  return RefreshIndicator(
                    onRefresh: () {
                      final userCubit = context.read<UserCubit>();
                      final vocabularyCubit = context.read<VocabularyCubit>();
                      return Future.wait([
                        userCubit.getProfile(forceRefresh: true),
                        vocabularyCubit.getAllTerms(force: true),
                      ]);
                    },
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: context.isTablet ? 750 : double.infinity,
                        ),
                        child: Skeletonizer(
                          enabled: isLoading,
                          effect: ShimmerEffect(
                            baseColor:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withValues(alpha: 0.15)
                                : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.5),
                            highlightColor:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withValues(alpha: 0.35)
                                : Theme.of(context).colorScheme.surfaceBright,
                          ),
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                            children: [
                              ProfileHeader(
                                username: username,
                                email: email,
                                isEnabled: isEnabled,
                                onEdit: () => _editProfile(username, email),
                              ),
                              const SizedBox(height: 28),

                              SettingsGroup(
                                title: l10n.preferences,
                                children: [
                                  SettingTile(
                                    icon: Icons.bookmark_outline_rounded,
                                    title: l10n.numberOfTerms,
                                    subtitle: termsCount,
                                    onTap: () {
                                      context.go(AppRoutes.vocabulary);
                                    },
                                  ),
                                  SettingTile(
                                    icon: Icons.lock_outline_rounded,
                                    title: 'Change Password',
                                    subtitle: 'Update your account password',
                                    onTap: _changePassword,
                                  ),
                                  BlocSelector<ThemeCubit, ThemeState, bool>(
                                    selector: (state) =>
                                        state.themeMode == ThemeMode.dark,
                                    builder: (context, isDark) {
                                      return SettingSwitch(
                                        icon: Icons.dark_mode_outlined,
                                        title: l10n.darkTheme,
                                        subtitle: l10n.darkThemeSubtitle,
                                        value: isDark,
                                        onChanged: (v) => context
                                            .read<ThemeCubit>()
                                            .toggleTheme(v),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              if (user != null &&
                                  (defaultTargetPlatform ==
                                          TargetPlatform.android ||
                                      defaultTargetPlatform ==
                                          TargetPlatform.iOS)) ...[
                                SettingsGroup(
                                  title: l10n.profileSocialAccounts,
                                  children: [
                                    SettingTile(
                                      icon: Icons.g_mobiledata,
                                      title: l10n.profileLinkGoogle,
                                      subtitle: l10n.profileLinkGoogleSubtitle,
                                      onTap: () => context.read<AuthBloc>().add(
                                        AuthSocialLinkRequested(
                                          provider: 'google',
                                          user: user,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                              ],

                              SettingsGroup(
                                title: l10n.support,
                                children: [
                                  SettingTile(
                                    icon: Icons.help_outline_rounded,
                                    title: l10n.helpAndSupport,
                                    subtitle: l10n.faqAndContact,
                                    onTap: _showHelp,
                                  ),
                                  SettingTile(
                                    icon: Icons.privacy_tip_outlined,
                                    title: l10n.privacyPolicy,
                                    subtitle: l10n.termsAndPrivacy,
                                    onTap: _showPrivacy,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Log out
                              Material(
                                color: scheme.errorContainer.withValues(
                                  alpha: 0.35,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  side: BorderSide(
                                    color: scheme.error.withValues(alpha: 0.3),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 4,
                                  ),
                                  leading: Icon(
                                    Icons.logout_rounded,
                                    color: scheme.error,
                                  ),
                                  title: Text(
                                    l10n.logOut,
                                    style: TextStyle(
                                      color: scheme.error,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onTap: _confirmLogout,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Delete Account (Store Compliance)
                              Material(
                                color: scheme.errorContainer.withValues(
                                  alpha: 0.12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  side: BorderSide(
                                    color: scheme.error.withValues(alpha: 0.3),
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 4,
                                  ),
                                  leading: Icon(
                                    Icons.delete_forever_rounded,
                                    color: scheme.error,
                                  ),
                                  title: Text(
                                    l10n.deleteAccount,
                                    style: TextStyle(
                                      color: scheme.error,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    l10n.deleteAccountSubtitle,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onTap: _confirmDeleteAccount,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
