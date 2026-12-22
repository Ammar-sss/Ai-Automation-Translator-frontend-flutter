import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/app.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/route/app_router.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';

import 'localized_test_app.dart';

class MockAuthBloc extends Mock implements AuthBloc;
class MockThemeCubit extends Mock implements ThemeCubit;
class MockLocaleCubit extends Mock implements LocaleCubit;
class MockNetworkCubit extends Mock implements NetworkCubit;
class MockServerHealthCubit extends Mock implements ServerHealthCubit;

void main() {
  late MockAuthBloc mockAuthBloc;
  late MockThemeCubit mockThemeCubit;
  late MockLocaleCubit mockLocaleCubit;
  late MockNetworkCubit mockNetworkCubit;
  late MockServerHealthCubit mockServerHealthCubit;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    mockThemeCubit = MockThemeCubit();
    mockLocaleCubit = MockLocaleCubit();
    mockNetworkCubit = MockNetworkCubit();
    mockServerHealthCubit = MockServerHealthCubit();

    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockAuthBloc.state).thenReturn(AuthUnAuthenticated());

    when(() => mockThemeCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockThemeCubit.state)
        .thenReturn(const ThemeLoaded(themeMode: ThemeMode.light));

    when(() => mockLocaleCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockLocaleCubit.state)
        .thenReturn(const LocaleState(locale: Locale('en')));

    when(() => mockNetworkCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockNetworkCubit.state)
        .thenReturn(const NetworkConnected([ConnectivityResult.wifi]));

    when(() => mockServerHealthCubit.stream)
        .thenAnswer((_) => const Stream.empty());
    when(() => mockServerHealthCubit.state).thenReturn(ServerAwake());
  });

  testWidgets(
    'App E2E flow: launches app, redirects unauthenticated user to Login Page',
    (tester) async {
      final appRouter = AppRouter(
        authBloc: mockAuthBloc,
        hasSeenOnboarding: true,
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: mockAuthBloc),
            BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
            BlocProvider<LocaleCubit>.value(value: mockLocaleCubit),
            BlocProvider<NetworkCubit>.value(value: mockNetworkCubit),
            BlocProvider<ServerHealthCubit>.value(value: mockServerHealthCubit),
          ],
          child: MyApp(router: appRouter.router),
        ),
      );

      await tester.pump();
      // Advance past the splash screen animation
      await tester.pump(const Duration(seconds: 4));
      // Pump to process GoRouter redirect
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify unauthenticated user lands on Login Page (Welcome Back!)
      expect(find.text('Welcome Back!'), findsOneWidget);
    },
  );
}
