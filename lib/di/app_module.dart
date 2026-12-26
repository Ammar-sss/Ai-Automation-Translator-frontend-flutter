import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/network/dio_client.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_service.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_api_service.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';
import 'package:smart_translator_test/features/translate/data/datasource/translate_remote_data_source.dart';
import 'package:smart_translator_test/features/user/data/datasource/user_remote_data_source.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart';

@module
abstract class AppModule {
  @lazySingleton
  AppDatabase get appDatabase => AppDatabase();

  @lazySingleton
  SecureStorageService get secureStorageService => SecureStorageService();

  @lazySingleton
  NetworkCubit get networkCubit => NetworkCubit();

  @lazySingleton
  ServerHealthService get serverHealthService => ServerHealthService();

  @lazySingleton
  ServerHealthCubit serverHealthCubit(
    ServerHealthService service,
    NetworkCubit networkCubit,
  ) => ServerHealthCubit(service: service, networkCubit: networkCubit);

  @injectable
  AudioPlayerService get audioPlayerService => AudioPlayerService();

  @preResolve
  @singleton
  Future<LocaleCubit> localeCubit(SecureStorageService storageService) async {
    final savedLocale = await storageService.getLocale();
    return LocaleCubit(
      storageService: storageService,
      initialLocale: Locale(
        savedLocale == null || savedLocale.isEmpty ? 'en' : savedLocale,
      ),
    );
  }

  @preResolve
  @singleton
  Future<ThemeCubit> themeCubit(SecureStorageService storageService) async {
    final savedTheme = await storageService.getThemeMode();
    return ThemeCubit(
      storageService: storageService,
      initialThemeMode: savedTheme == 'dark' ? ThemeMode.dark : ThemeMode.light,
    );
  }

  @lazySingleton
  DioClient dioClient(
    SecureStorageService storageService,
    NetworkCubit networkCubit,
    LocaleCubit localeCubit,
  ) => DioClient(
    storage: storageService,
    networkCubit: networkCubit,
    getSelectedLanguage: () => localeCubit.state.locale.languageCode,
    onUnauthenticated: () => GetIt.I<AuthBloc>().add(AuthSessionExpired()),
  );

  @lazySingleton
  AuthApiService authApiService(DioClient dioClient) =>
      AuthApiService(dioClient.dio);

  @lazySingleton
  TranslateRemoteDataSource translateRemoteDataSource(DioClient dioClient) =>
      TranslateRemoteDataSource(dioClient.dio);

  @lazySingleton
  UserRemoteDataSource userRemoteDataSource(DioClient dioClient) =>
      UserRemoteDataSource(dioClient.dio);

  @lazySingleton
  VocabularyRemoteDatasource vocabularyRemoteDatasource(DioClient dioClient) =>
      VocabularyRemoteDatasource(dioClient.dio);

  @lazySingleton
  ElevenLabsService elevenLabsService(
    DioClient dioClient,
    SecureStorageService storageService,
  ) => ElevenLabsService(dioClient.dio, storageService);
}
