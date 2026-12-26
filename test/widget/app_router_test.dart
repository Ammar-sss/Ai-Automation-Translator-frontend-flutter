import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/route/app_router.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';

class MockAuthBloc extends Mock implements AuthBloc;

void main() {
  late MockAuthBloc mockAuthBloc;
  late AppRouter appRouter;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  test('redirects to splash when AuthState is AuthInitial', () {
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
    appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: true);

    final redirectLocation = appRouter.handleRedirect(
      null,
      GoRouterStateFake('/home'),
    );
    expect(redirectLocation, AppRoutes.splash);
  });

  test(
    'sends an unauthenticated app from splash to login after auth check',
    () {
      when(() => mockAuthBloc.state).thenReturn(AuthUnAuthenticated());
      appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: true);

      final redirectLocation = appRouter.handleRedirect(
        null,
        GoRouterStateFake(AppRoutes.splash),
      );

      expect(redirectLocation, AppRoutes.login);
    },
  );

  test('sends an unauthenticated first launch from splash to onboarding', () {
    when(() => mockAuthBloc.state).thenReturn(AuthUnAuthenticated());
    appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: false);

    final redirectLocation = appRouter.handleRedirect(
      null,
      GoRouterStateFake(AppRoutes.splash),
    );

    expect(redirectLocation, AppRoutes.onBoarding);
  });

  test('sends an authenticated app from splash to home after auth check', () {
    when(() => mockAuthBloc.state).thenReturn(
      AuthAuthenticated(
        user: const UserEntity(
          id: 1,
          username: 'u',
          email: 'e@e.com',
          enabled: true,
        ),
      ),
    );
    appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: true);

    final redirectLocation = appRouter.handleRedirect(
      null,
      GoRouterStateFake(AppRoutes.splash),
    );

    expect(redirectLocation, AppRoutes.home);
  });

  test(
    'redirects unauthenticated user from protected route (/home) to /login',
    () {
      when(() => mockAuthBloc.state).thenReturn(AuthUnAuthenticated());
      appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: true);

      final redirectLocation = appRouter.handleRedirect(
        null,
        GoRouterStateFake('/home'),
      );
      expect(redirectLocation, AppRoutes.login);
    },
  );

  test(
    'allows unauthenticated user to stay on /login, /register, or /onboarding',
    () {
      when(() => mockAuthBloc.state).thenReturn(AuthUnAuthenticated());
      appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: true);

      final loginRedirect = appRouter.handleRedirect(
        null,
        GoRouterStateFake('/login'),
      );
      expect(loginRedirect, isNull);

      final registerRedirect = appRouter.handleRedirect(
        null,
        GoRouterStateFake('/register'),
      );
      expect(registerRedirect, isNull);

      final onboardingRedirect = appRouter.handleRedirect(
        null,
        GoRouterStateFake('/onboarding'),
      );
      expect(onboardingRedirect, isNull);
    },
  );

  test('redirects authenticated user from /login or /onboarding to /home', () {
    when(() => mockAuthBloc.state).thenReturn(
      AuthAuthenticated(
        user: const UserEntity(
          id: 1,
          username: 'u',
          email: 'e@e.com',
          enabled: true,
        ),
      ),
    );
    appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: true);

    final loginRedirect = appRouter.handleRedirect(
      null,
      GoRouterStateFake('/login'),
    );
    expect(loginRedirect, AppRoutes.home);

    final onboardingRedirect = appRouter.handleRedirect(
      null,
      GoRouterStateFake('/onboarding'),
    );
    expect(onboardingRedirect, AppRoutes.home);
  });

  test('allows authenticated user to proceed to /home or /profile', () {
    when(() => mockAuthBloc.state).thenReturn(
      AuthAuthenticated(
        user: const UserEntity(
          id: 1,
          username: 'u',
          email: 'e@e.com',
          enabled: true,
        ),
      ),
    );
    appRouter = AppRouter(authBloc: mockAuthBloc, hasSeenOnboarding: true);

    final homeRedirect = appRouter.handleRedirect(
      null,
      GoRouterStateFake('/home'),
    );
    expect(homeRedirect, isNull);

    final profileRedirect = appRouter.handleRedirect(
      null,
      GoRouterStateFake('/profile'),
    );
    expect(profileRedirect, isNull);
  });
}

class GoRouterStateFake extends Fake implements GoRouterState {
  new(this.matchedLocation);

  @override
  final String matchedLocation;
}
