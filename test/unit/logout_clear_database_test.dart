import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/domain/entities/auth_session_entity.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart'
    as models;
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

import '../support/either_test_helpers.dart';

class FakeAuthRepository implements AuthRepository {
  new({this.db, this.loginUser, this.refreshUser});

  final AppDatabase? db;
  final UserEntity? loginUser;
  final UserEntity? refreshUser;
  bool logoutCalled = false;

  @override
  Future<Either<AppFailure, Unit>> clearLocalData() async {
    if (db != null) {
      await db!.clearAllData();
    }
    return rightUnit();
  }

  @override
  Future<Either<AppFailure, Unit>> deleteMyAccount({
    required String password,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> requestPasswordReset({
    required String email,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, AuthSessionEntity>> login({
    required String email,
    required String password,
  }) async => right(
    AuthSessionEntity(
      token: 'token',
      refreshToken: 'refresh',
      expiresIn: 3600,
      refreshExpiresIn: 7200,
      user: loginUser,
      roles: const [],
    ),
  );

  @override
  Future<Either<AppFailure, Unit>> logout({
    required String refreshToken,
  }) async {
    logoutCalled = true;
    return rightUnit();
  }

  @override
  Future<Either<AppFailure, AuthSessionEntity>> refreshToken({
    required String refreshToken,
  }) async => right(
    AuthSessionEntity(
      token: 'token2',
      refreshToken: 'refresh2',
      expiresIn: 3600,
      refreshExpiresIn: 7200,
      user: refreshUser,
      roles: const [],
    ),
  );

  @override
  Future<Either<AppFailure, Unit>> register({
    required String username,
    required String email,
    required String password,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> resendCode({required String email}) async =>
      rightUnit();

  @override
  Future<Either<AppFailure, Unit>> verifyCode({
    required String email,
    required String code,
    String password = '',
  }) async => rightUnit();
}

class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> values = {'refresh_token': 'fake_refresh_token'};
  bool failUserDelete = false;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value != null) {
      values[key] = value;
    } else {
      values.remove(key);
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failUserDelete && key == 'user_json') {
      throw StateError('Unable to clear cached user');
    }
    values.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FolderDao folderDao;
  late VocabularyDao vocabularyDao;
  late FakeAuthRepository authRepository;
  late SecureStorageService storageService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(executor: NativeDatabase.memory());
    folderDao = FolderDao(db);
    vocabularyDao = VocabularyDao(db);
    authRepository = FakeAuthRepository(db: db);
    storageService = SecureStorageService(storage: FakeSecureStorage());
  });

  tearDown(() async {
    await db.close();
  });

  group('Logout Clear Database Tests', () {
    test(
      'AuthLogoutRequested clears all SQLite tables and user tokens',
      () async {
        final folderId = await folderDao.createFolder('User A Folder');
        await vocabularyDao.saveTermToFolder(
          term: models.Term(
            id: 1,
            termWord: 'apple',
            termDefinitions: {
              const TermDefinition(id: 1, definition: 'A fruit'),
            },
            termExamples: {},
            exampleDefinitions: {},
          ),
          folderId: folderId,
        );

        // Confirm data exists prior to logout
        expect(await vocabularyDao.getTermsCount(), equals(1));
        final initialFolders = await folderDao.getAllFoldersWithTermCount();
        expect(initialFolders.length, equals(1));

        final authBloc = AuthBloc(
          authRepository: authRepository,
          storageService: storageService,
        );

        authBloc.add(AuthLogoutRequested());
        await expectLater(
          authBloc.stream,
          emitsInOrder([isA<AuthLogoutLoading>(), isA<AuthUnAuthenticated>()]),
        );

        // Verify DB cleared
        expect(await vocabularyDao.getTermsCount(), equals(0));
        final postLogoutFolders = await folderDao.getAllFoldersWithTermCount();
        expect(postLogoutFolders, isEmpty);
        expect(authRepository.logoutCalled, isTrue);
      },
    );

    test('switching accounts preserves terms and replaces cached user profile', () async {
      final folderId = await folderDao.createFolder('Shared Folder');
      await vocabularyDao.saveTermToFolder(
        term: models.Term(
          id: 1,
          termWord: 'apple',
          termDefinitions: {const TermDefinition(id: 1, definition: 'A fruit')},
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: folderId,
      );

      final fakeStorage = FakeSecureStorage()
        ..values['last_user_id'] = '1'
        ..values['user_json'] =
            '{"id":1,"username":"old_user","email":"old@example.com","enabled":true}';
      storageService = SecureStorageService(storage: fakeStorage);
      authRepository = FakeAuthRepository(
        db: db,
        loginUser: const UserEntity(
          id: 2,
          username: 'new_user',
          email: 'new@example.com',
          enabled: true,
        ),
      );
      final authBloc = AuthBloc(
        authRepository: authRepository,
        storageService: storageService,
      );

      authBloc.add(
        AuthLoginRequested(email: 'new@example.com', password: 'password'),
      );
      await expectLater(
        authBloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthAuthenticated>()]),
      );

      expect(await vocabularyDao.getTermsCount(), 1);
      expect((await vocabularyDao.getAllTerms()).single.termWord, 'apple');
      final savedUser =
          jsonDecode(fakeStorage.values['user_json']!) as Map<String, dynamic>;
      expect(savedUser['username'], 'new_user');
      expect(savedUser['email'], 'new@example.com');
      await authBloc.close();
    });

    test(
      'account switch fails closed when cached profile cannot be cleared',
      () async {
        final fakeStorage = FakeSecureStorage()
          ..values['last_user_id'] = '1'
          ..values['user_json'] = '{"id":1,"username":"old_user","email":"old@example.com","enabled":true}'
          ..failUserDelete = true;
        storageService = SecureStorageService(storage: fakeStorage);
        await storageService.saveToken('new_access', 'new_refresh');
        authRepository = FakeAuthRepository(
          db: db,
          loginUser: const UserEntity(
            id: 2,
            username: 'new_user',
            email: 'new@example.com',
            enabled: true,
          ),
        );
        final authBloc = AuthBloc(
          authRepository: authRepository,
          storageService: storageService,
        );

        authBloc.add(
          AuthLoginRequested(email: 'new@example.com', password: 'password'),
        );
        await expectLater(
          authBloc.stream,
          emitsInOrder([isA<AuthLoading>(), isA<AuthFailure>()]),
        );

        expect(await storageService.hasAccessToken(), isFalse);
        expect(await storageService.getLastUserId(), isNull);
        expect(fakeStorage.values['user_json'], contains('old@example.com'));
        await authBloc.close();
      },
    );

    test('refresh account switch preserves terms and replaces cached profile', () async {
      final folderId = await folderDao.createFolder('Shared Folder');
      await vocabularyDao.saveTermToFolder(
        term: models.Term(
          id: 1,
          termWord: 'apple',
          termDefinitions: {const TermDefinition(id: 1, definition: 'A fruit')},
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: folderId,
      );

      final fakeStorage = FakeSecureStorage()
        ..values['last_user_id'] = '1'
        ..values['user_json'] =
            '{"id":1,"username":"old_user","email":"old@example.com","enabled":true}';
      storageService = SecureStorageService(storage: fakeStorage);
      authRepository = FakeAuthRepository(
        db: db,
        refreshUser: const UserEntity(
          id: 2,
          username: 'new_user',
          email: 'new@example.com',
          enabled: true,
        ),
      );
      final authBloc = AuthBloc(
        authRepository: authRepository,
        storageService: storageService,
      );

      authBloc.add(AuthRefreshTokenRequested());
      await expectLater(
        authBloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthAuthenticated>()]),
      );

      expect(await vocabularyDao.getTermsCount(), 1);
      expect((await vocabularyDao.getAllTerms()).single.termWord, 'apple');
      final savedUser =
          jsonDecode(fakeStorage.values['user_json']!) as Map<String, dynamic>;
      expect(savedUser['username'], 'new_user');
      expect(savedUser['email'], 'new@example.com');
      await authBloc.close();
    });

    test('AuthSessionExpired clears tokens but preserves local SQLite database data', () async {
      final folderId = await folderDao.createFolder('Local Unsynced Folder');
      await vocabularyDao.saveTermToFolder(
        term: models.Term(
          id: 1,
          termWord: 'local_word',
          termDefinitions: {
            const TermDefinition(id: 1, definition: 'Local definition'),
          },
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: folderId,
      );

      expect(await vocabularyDao.getTermsCount(), equals(1));

      final authBloc = AuthBloc(
        authRepository: authRepository,
        storageService: storageService,
      );

      authBloc.add(AuthSessionExpired());
      await expectLater(
        authBloc.stream,
        emitsInOrder([isA<AuthUnAuthenticated>()]),
      );

      // Verify DB data is preserved for local-first sync
      expect(await vocabularyDao.getTermsCount(), equals(1));
      final folders = await folderDao.getAllFoldersWithTermCount();
      expect(folders.length, equals(1));
    });
  });
}
