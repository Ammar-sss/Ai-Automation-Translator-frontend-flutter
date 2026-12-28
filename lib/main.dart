import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:smart_translator_test/app.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/dio_client.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/route/app_router.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';
import 'package:smart_translator_test/core/services/pronunciation_cubit.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/di/injection.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/home/presentation/controller/home_cubit.dart';
import 'package:smart_translator_test/features/practice/presentation/controller/practice_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ErrorReporter.init(
    appRunner: () async {
      await _bootstrapApp();
    },
  );
}

Future<void> _bootstrapApp() async {
  await Future.wait(
    AppLocalizations.supportedLocales.map(
      (locale) => initializeDateFormatting(locale.toString()),
    ),
  );

  await configureDependencies();
  final storageService = getIt<SecureStorageService>();
  final authBloc = getIt<AuthBloc>()..add(AuthCheckRequested());
  final hasSeenOnboarding = await storageService.hasSeenOnboarding();
  final appRouter = AppRouter(
    authBloc: authBloc,
    hasSeenOnboarding: hasSeenOnboarding,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SecureStorageService>.value(value: storageService),
        RepositoryProvider<AudioPlayerService>(
          create: (_) => getIt<AudioPlayerService>(),
          dispose: (service) => unawaited(service.dispose()),
        ),
        RepositoryProvider.value(value: getIt<DioClient>()),
        RepositoryProvider.value(value: getIt<ElevenLabsService>()),
      ],
      child: ChangeNotifierProvider<PracticeStreakService>.value(
        value: getIt<PracticeStreakService>(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<NetworkCubit>.value(value: getIt<NetworkCubit>()),
            BlocProvider.value(value: authBloc),
            BlocProvider<ServerHealthCubit>.value(
              value: getIt<ServerHealthCubit>(),
            ),
            BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
            BlocProvider<LocaleCubit>.value(value: getIt<LocaleCubit>()),
            BlocProvider<TranslateCubit>(
              create: (_) => getIt<TranslateCubit>(),
            ),
            BlocProvider<VocabularyCubit>(
              create: (_) => getIt<VocabularyCubit>(),
            ),
            BlocProvider<HomeCubit>(create: (_) => getIt<HomeCubit>()),
            BlocProvider<FolderCubit>(create: (_) => getIt<FolderCubit>()),
            BlocProvider<FolderTermsCubit>(
              create: (_) => getIt<FolderTermsCubit>(),
            ),
            BlocProvider<PracticeCubit>(create: (_) => getIt<PracticeCubit>()),
            BlocProvider<UserCubit>(create: (_) => getIt<UserCubit>()),
            BlocProvider<PronunciationCubit>(
              create: (_) => getIt<PronunciationCubit>(),
            ),
          ],
          child: MyApp(router: appRouter.router),
        ),
      ),
    ),
  );
}
