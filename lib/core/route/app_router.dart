import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/widgets/main_shell.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/login_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/register_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/reset_password_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/splash_page.dart';
import 'package:smart_translator_test/features/auth/presentation/pages/verify_code_page.dart';
import 'package:smart_translator_test/features/home/presentation/pages/home.dart';
import 'package:smart_translator_test/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:smart_translator_test/features/setting/presentation/pages/setting_page.dart';
import 'package:smart_translator_test/features/translate/presentation/pages/translate_page.dart';
import 'package:smart_translator_test/features/user/presentation/pages/profile_page.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/folder_terms_page.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/synced_vocabulary_page.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/vocabulary_page.dart';

import '../../features/practice/presentation/pages/practice_page.dart';

class OnRouterRefreshStream extends ChangeNotifier {
  new(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

class AppRouter {
  new({required this.authBloc, required this.hasSeenOnboarding})
    : initialLocation = AppRoutes.splash;

  final AuthBloc authBloc;
  final bool hasSeenOnboarding;
  late final String initialLocation;

  String? handleRedirect(BuildContext? context, GoRouterState state) {
    final authState = authBloc.state;
    final currentLocation = state.matchedLocation;

    if (authState is AuthInitial && currentLocation == AppRoutes.splash) {
      return null;
    }

    if (authState is AuthInitial) {
      return AppRoutes.splash;
    }

    final isLoggingIn = currentLocation == AppRoutes.login;
    final isRegistering = currentLocation == AppRoutes.register;
    final isVerifyingCode = currentLocation == AppRoutes.verifyCode;
    final isForgotPassword = currentLocation == AppRoutes.forgotPassword;
    final isResetPassword = currentLocation == AppRoutes.resetPassword;
    final isOnBoarding = currentLocation == AppRoutes.onBoarding;
    final isSplash = currentLocation == AppRoutes.splash;
    final isAuthenticated =
        authState is AuthAuthenticated ||
        authState is AuthAccountDeletionFailure;

    if (!isAuthenticated &&
        !isLoggingIn &&
        !isRegistering &&
        !isVerifyingCode &&
        !isForgotPassword &&
        !isResetPassword &&
        !isOnBoarding) {
      return hasSeenOnboarding ? AppRoutes.login : AppRoutes.onBoarding;
    }

    if (isAuthenticated) {
      if (isSplash ||
          isOnBoarding ||
          isLoggingIn ||
          isRegistering ||
          isVerifyingCode ||
          isForgotPassword ||
          isResetPassword) {
        return AppRoutes.home;
      }
    }

    return null;
  }

  late final router = GoRouter(
    initialLocation: initialLocation,
    refreshListenable: OnRouterRefreshStream(authBloc.stream),
    redirect: handleRedirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onBoarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyCode,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Map<String, dynamic>) {
            return VerifyCodePage(
              email: extra['email'] as String? ?? '',
              password: extra['password'] as String? ?? '',
            );
          }
          final email = extra as String? ?? '';
          return VerifyCodePage(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) {
          final email = state.extra as String? ?? '';
          return ResetPasswordPage(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.setting,
        builder: (context, state) => const SettingPage(),
      ),
      GoRoute(
        path: AppRoutes.vocabularySynced,
        builder: (context, state) => const SyncedVocabularyPage(),
      ),
      GoRoute(
        path: AppRoutes.folderTerms,
        builder: (context, state) {
          final folder = state.extra as FolderEntity?;
          if (folder == null) {
            return const Scaffold(
              body: Center(child: Text('Folder not found')),
            );
          }
          return FolderTermsPage(folder: folder);
        },
      ),
      GoRoute(
        path: AppRoutes.practice,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is FolderEntity) {
            return PracticePage(folder: extra);
          } else if (extra is List<TermEntity>) {
            return PracticePage(initialTerms: extra);
          } else if (extra is Map<String, dynamic>) {
            return PracticePage(
              folder: extra['folder'] as FolderEntity?,
              initialTerms: extra['terms'] as List<TermEntity>?,
            );
          }
          return const PracticePage();
        },
      ),

      // Routes WITH bottom navigation bar (Managed globally by MainShell):
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // Tab 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const Home(),
              ),
            ],
          ),
          // Tab 1: Translate
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.translate,
                builder: (context, state) => const TranslatePage(),
              ),
            ],
          ),
          // Tab 2: Vocabulary
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.vocabulary,
                builder: (context, state) => const VocabularyPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
