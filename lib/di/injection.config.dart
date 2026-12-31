// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:smart_translator_test/core/network/dio_client.dart' as _i805;
import 'package:smart_translator_test/core/network/elevenlabs_service.dart'
    as _i213;
import 'package:smart_translator_test/core/network/network_cubit.dart' as _i978;
import 'package:smart_translator_test/core/network/server_health_cubit.dart'
    as _i328;
import 'package:smart_translator_test/core/network/server_health_service.dart'
    as _i1064;
import 'package:smart_translator_test/core/services/audio_player_service.dart'
    as _i481;
import 'package:smart_translator_test/core/services/pronunciation_cubit.dart'
    as _i761;
import 'package:smart_translator_test/core/storage/app_database.dart' as _i99;
import 'package:smart_translator_test/core/storage/practice_streak_service.dart'
    as _i767;
import 'package:smart_translator_test/core/storage/secure_storage_service.dart'
    as _i802;
import 'package:smart_translator_test/di/app_module.dart' as _i929;
import 'package:smart_translator_test/features/auth/data/datasource/auth_api_service.dart'
    as _i413;
import 'package:smart_translator_test/features/auth/data/datasource/auth_local_data_source.dart'
    as _i777;
import 'package:smart_translator_test/features/auth/data/datasource/auth_remote_data_source.dart'
    as _i844;
import 'package:smart_translator_test/features/auth/data/repositories/auth_repository_impl.dart'
    as _i205;
import 'package:smart_translator_test/features/auth/data/services/social_identity_provider_impl.dart'
    as _i129;
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart'
    as _i649;
import 'package:smart_translator_test/features/auth/domain/services/social_identity_provider.dart'
    as _i364;
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart'
    as _i646;
import 'package:smart_translator_test/features/home/presentation/controller/home_cubit.dart'
    as _i792;
import 'package:smart_translator_test/features/practice/presentation/controller/practice_cubit.dart'
    as _i1063;
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart'
    as _i812;
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart'
    as _i116;
import 'package:smart_translator_test/features/translate/data/datasource/translate_remote_data_source.dart'
    as _i97;
import 'package:smart_translator_test/features/translate/data/repositories/translate_repository_impl.dart'
    as _i122;
import 'package:smart_translator_test/features/translate/domain/repositories/translate_repository.dart'
    as _i467;
import 'package:smart_translator_test/features/translate/presentation/controller/translate_cubit.dart'
    as _i23;
import 'package:smart_translator_test/features/user/data/datasource/user_remote_data_source.dart'
    as _i342;
import 'package:smart_translator_test/features/user/data/repositories/user_repository_impl.dart'
    as _i246;
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart'
    as _i4;
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart'
    as _i121;
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_dao.dart'
    as _i14;
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_local_datasource.dart'
    as _i525;
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_dao.dart'
    as _i304;
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_local_datasource.dart'
    as _i574;
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart'
    as _i815;
import 'package:smart_translator_test/features/vocabulary/data/repositories/folder_repository_impl.dart'
    as _i545;
import 'package:smart_translator_test/features/vocabulary/data/repositories/vocabulary_repository_impl.dart'
    as _i265;
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart'
    as _i558;
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart'
    as _i253;
import 'package:smart_translator_test/features/vocabulary/domain/usecases/sync_term_use_case.dart'
    as _i530;
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart'
    as _i648;
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart'
    as _i772;
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart'
    as _i190;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    gh.factory<_i481.AudioPlayerService>(() => appModule.audioPlayerService);
    gh.lazySingleton<_i99.AppDatabase>(
      () => appModule.appDatabase,
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i802.SecureStorageService>(
      () => appModule.secureStorageService,
    );
    gh.lazySingleton<_i978.NetworkCubit>(
      () => appModule.networkCubit,
      dispose: (i) => i.close(),
    );
    gh.lazySingleton<_i1064.ServerHealthService>(
      () => appModule.serverHealthService,
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i364.SocialIdentityProvider>(
      () => _i129.SocialIdentityProviderImpl(),
    );
    gh.lazySingleton<_i777.AuthLocalDataSource>(
      () => _i777.AuthLocalDataSourceImpl(db: gh<_i99.AppDatabase>()),
    );
    gh.lazySingleton<_i328.ServerHealthCubit>(
      () => appModule.serverHealthCubit(
        gh<_i1064.ServerHealthService>(),
        gh<_i978.NetworkCubit>(),
      ),
      dispose: (i) => i.close(),
    );
    gh.factory<_i14.FolderDao>(() => _i14.FolderDao(gh<_i99.AppDatabase>()));
    gh.factory<_i304.VocabularyDao>(
      () => _i304.VocabularyDao(gh<_i99.AppDatabase>()),
    );
    gh.lazySingleton<_i767.PracticeStreakService>(
      () => _i767.PracticeStreakService(
        storage: gh<_i802.SecureStorageService>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i525.FolderLocalDataSource>(
      () => _i525.FolderLocalDataSourceImpl(
        folderDao: gh<_i14.FolderDao>(),
        vocabularyDao: gh<_i304.VocabularyDao>(),
      ),
    );
    await gh.singletonAsync<_i812.LocaleCubit>(
      () => appModule.localeCubit(gh<_i802.SecureStorageService>()),
      preResolve: true,
    );
    await gh.singletonAsync<_i116.ThemeCubit>(
      () => appModule.themeCubit(gh<_i802.SecureStorageService>()),
      preResolve: true,
    );
    gh.lazySingleton<_i558.FolderRepository>(
      () => _i545.FolderRepositoryImpl(
        localDataSource: gh<_i525.FolderLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i574.VocabularyLocalDataSource>(
      () => _i574.VocabularyLocalDataSourceImpl(dao: gh<_i304.VocabularyDao>()),
    );
    gh.lazySingleton<_i805.DioClient>(
      () => appModule.dioClient(
        gh<_i802.SecureStorageService>(),
        gh<_i978.NetworkCubit>(),
        gh<_i812.LocaleCubit>(),
      ),
    );
    gh.factory<_i1063.PracticeCubit>(
      () =>
          _i1063.PracticeCubit(folderRepository: gh<_i558.FolderRepository>()),
    );
    gh.factory<_i648.FolderCubit>(
      () => _i648.FolderCubit(folderRepository: gh<_i558.FolderRepository>()),
    );
    gh.factory<_i772.FolderTermsCubit>(
      () => _i772.FolderTermsCubit(
        folderRepository: gh<_i558.FolderRepository>(),
      ),
    );
    gh.lazySingleton<_i413.AuthApiService>(
      () => appModule.authApiService(gh<_i805.DioClient>()),
    );
    gh.lazySingleton<_i97.TranslateRemoteDataSource>(
      () => appModule.translateRemoteDataSource(gh<_i805.DioClient>()),
    );
    gh.lazySingleton<_i342.UserRemoteDataSource>(
      () => appModule.userRemoteDataSource(gh<_i805.DioClient>()),
    );
    gh.lazySingleton<_i815.VocabularyRemoteDatasource>(
      () => appModule.vocabularyRemoteDatasource(gh<_i805.DioClient>()),
    );
    gh.lazySingleton<_i4.UserRepository>(
      () => _i246.UserRepositoryImpl(
        userRemoteDataSource: gh<_i342.UserRemoteDataSource>(),
        secureStorageService: gh<_i802.SecureStorageService>(),
      ),
    );
    gh.lazySingleton<_i253.VocabularyRepository>(
      () => _i265.VocabularyRepositoryImpl(
        vocabularyRemoteDatasource: gh<_i815.VocabularyRemoteDatasource>(),
        vocabularyLocalDataSource: gh<_i574.VocabularyLocalDataSource>(),
      ),
    );
    gh.factory<_i792.HomeCubit>(
      () => _i792.HomeCubit(
        vocabularyRepository: gh<_i253.VocabularyRepository>(),
        practiceStreakService: gh<_i767.PracticeStreakService>(),
      ),
    );
    gh.lazySingleton<_i467.TranslateRepository>(
      () => _i122.TranslateRepositoryImpl(
        translateRemoteDataSource: gh<_i97.TranslateRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i844.AuthRemoteDataSource>(
      () => _i844.AuthRemoteDataSourceImpl(
        apiService: gh<_i413.AuthApiService>(),
      ),
    );
    gh.factory<_i23.TranslateCubit>(
      () => _i23.TranslateCubit(
        translateRepository: gh<_i467.TranslateRepository>(),
      ),
    );
    gh.lazySingleton<_i649.AuthRepository>(
      () => _i205.AuthRepositoryImpl(
        authRemoteDataSource: gh<_i844.AuthRemoteDataSource>(),
        storageService: gh<_i802.SecureStorageService>(),
        localDataSource: gh<_i777.AuthLocalDataSource>(),
        socialIdentityProvider: gh<_i364.SocialIdentityProvider>(),
      ),
    );
    gh.lazySingleton<_i213.ElevenLabsService>(
      () => appModule.elevenLabsService(
        gh<_i805.DioClient>(),
        gh<_i802.SecureStorageService>(),
      ),
    );
    gh.factory<_i121.UserCubit>(
      () => _i121.UserCubit(userRepository: gh<_i4.UserRepository>()),
    );
    gh.factory<_i530.SyncTermUseCase>(
      () => _i530.SyncTermUseCase(gh<_i253.VocabularyRepository>()),
    );
    gh.lazySingleton<_i646.AuthBloc>(
      () => _i646.AuthBloc(
        authRepository: gh<_i649.AuthRepository>(),
        storageService: gh<_i802.SecureStorageService>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i190.VocabularyCubit>(
      () => _i190.VocabularyCubit(gh<_i253.VocabularyRepository>()),
    );
    gh.factory<_i761.PronunciationCubit>(
      () => _i761.PronunciationCubit(
        elevenLabsService: gh<_i213.ElevenLabsService>(),
        audioPlayerService: gh<_i481.AudioPlayerService>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i929.AppModule {}
