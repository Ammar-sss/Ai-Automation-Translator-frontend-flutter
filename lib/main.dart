import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/dio_client.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_service.dart';
import 'package:smart_translator_test/core/route/app_router.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_api_service.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:smart_translator_test/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';
import 'package:smart_translator_test/features/translate/data/datasource/translate_remote_data_source.dart';
import 'package:smart_translator_test/features/translate/data/repositories/translate_repository_impl.dart';
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart';
import 'package:smart_translator_test/features/user/data/datasource/user_remote_data_source.dart';
import 'package:smart_translator_test/features/user/data/repositories/user_repository_impl.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/repositories/folder_repository_impl.dart';
import 'package:smart_translator_test/features/vocabulary/data/repositories/vocabulary_repository_impl.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ErrorReporter.init(
    appRunner: () async {
      await _bootstrapApp();
    },
  );
}

Future<void> _bootstrapApp() async {
  final storageService = SecureStorageService();
  final networkCubit = NetworkCubit();

  late final AuthBloc authBloc;

  final dioClient = DioClient(
    storage: storageService,
    networkCubit: networkCubit,
    onUnauthenticated: () {
      authBloc.add(AuthSessionExpired());
    },
  );

  final authApiService = AuthApiService(dioClient.dio);
  final authRemoteDataSource = AuthRemoteDataSourceImpl(
    apiService: authApiService,
  );

  final authRepository = AuthRepositoryImpl(
    authRemoteDataSource: authRemoteDataSource,
    storageService: storageService,
  );

  authBloc = AuthBloc(
    authRepository: authRepository,
    storageService: storageService,
  )..add(AuthCheckRequested());

  // Server health checker
  final serverHealthService = ServerHealthService();
  final serverHealthCubit = ServerHealthCubit(
    service: serverHealthService,
    networkCubit: networkCubit,
  );

  final savedThemeStr = await storageService.getThemeMode();
  final initialThemeMode = savedThemeStr == 'dark'
      ? ThemeMode.dark
      : ThemeMode.light;
  final themeCubit = ThemeCubit(
    storageService: storageService,
    initialThemeMode: initialThemeMode,
  );

  final savedLocaleStr = await storageService.getLocale();
  final initialLocale = (savedLocaleStr != null && savedLocaleStr.isNotEmpty)
      ? Locale(savedLocaleStr)
      : const Locale('en');
  final localeCubit = LocaleCubit(
    storageService: storageService,
    initialLocale: initialLocale,
  );

  final translateRemoteDataSource = TranslateRemoteDataSource(dioClient.dio);
  final translateRepository = TranslateRepositoryImpl(
    translateRemoteDataSource: translateRemoteDataSource,
  );
  final translateCubit = TranslateCubit(
    translateRepository: translateRepository,
  );

  final vocabularyRemoteDataSource = VocabularyRemoteDatasource(dioClient.dio);
  final vocabularyRepository = VocabularyRepositoryImpl(
    vocabularyRemoteDatasource: vocabularyRemoteDataSource,
  );
  final vocabularyCubit = VocabularyCubit(vocabularyRepository);
  final folderRepository = FolderRepositoryImpl();
  final folderCubit = FolderCubit(folderRepository: folderRepository)
    ..loadFolders();
  final folderTermsCubit = FolderTermsCubit(folderRepository: folderRepository);

  final userRemoteDataSource = UserRemoteDataSource(dioClient.dio);
  final userRepository = UserRepositoryImpl(
    userRemoteDataSource: userRemoteDataSource,
    secureStorageService: storageService,
  );
  // Profile is fetched reactively upon authentication inside MainShell rather than eagerly at startup
  final userCubit = UserCubit(userRepository: userRepository);

  final elevenLabsService = ElevenLabsService(dioClient.dio, storageService);

  final hasSeenOnboarding = await storageService.hasSeenOnboarding();
  final appRouter = AppRouter(
    authBloc: authBloc,
    hasSeenOnboarding: hasSeenOnboarding,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: dioClient),
        RepositoryProvider.value(value: elevenLabsService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: networkCubit),
          BlocProvider.value(value: authBloc),
          BlocProvider.value(value: serverHealthCubit),
          BlocProvider.value(value: themeCubit),
          BlocProvider.value(value: localeCubit),
          BlocProvider.value(value: translateCubit),
          BlocProvider.value(value: vocabularyCubit),
          BlocProvider.value(value: folderCubit),
          BlocProvider.value(value: folderTermsCubit),
          BlocProvider.value(value: userCubit),
        ],
        child: MyApp(router: appRouter.router),
      ),
    ),
  );
}
