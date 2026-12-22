import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/models/login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/login_response.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/models/register_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/user/data/models/user.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart'
    as models;
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

class FakeAuthRepository implements AuthRepository {
  new({this.db, this.loginUser, this.refreshUser});

  final AppDatabase? db;
  final User? loginUser;
  final User? refreshUser;
  bool logoutCalled = false;

  @override
  Future<void> clearLocalData() async {
    if (db != null) {
      await db!.clearAllData();
    }
  }

  @override
  Future<void> deleteMyAccount() async {}

  @override
  Future<LoginResponse> login(LoginRequest request) async => LoginResponse(
    token: 'token',
    refreshToken: 'refresh',
    expiresIn: 3600,
    refreshExpiresIn: 7200,
    user: loginUser,
    roles: [],
  );

  @override
  Future<void> logout(RefreshTokenRequest request) async {
    logoutCalled = true;
  }

  @override
  Future<LoginResponse> refreshToken(RefreshTokenRequest request) async =>
      LoginResponse(
        token: 'token2',
        refreshToken: 'refresh2',
        expiresIn: 3600,
        refreshExpiresIn: 7200,
        user: refreshUser,
        roles: [],
      );

  @override
  Future<void> register(RegisterRequest request) async {}

  @override
  Future<void> resendCode(ResendCodeRequest request) {
    // TODO(developer): implement resendCode
    throw UnimplementedError();
  }

  @override
  Future<void> verifyCode(VerifyCodeRequest request) {
    // TODO(developer): implement verifyCode
    throw UnimplementedError();
  }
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
  late AppDatabase db;
  late FakeAuthRepository authRepository;
  late SecureStorageService storageService;

  setUp(() {
    db = AppDatabase(executor: NativeDatabase.memory());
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
        final folderId = await db.createFolder('User A Folder');
        await db.saveTermToFolder(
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
        expect(await db.getTermsCount(), equals(1));
        final initialFolders = await db.getAllFoldersWithTermCount();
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
        expect(await db.getTermsCount(), equals(0));
        final postLogoutFolders = await db.getAllFoldersWithTermCount();
        expect(postLogoutFolders, isEmpty);
        expect(authRepository.logoutCalled, isTrue);
      },
    );

    test('switching accounts preserves terms and replaces cached user profile', () async {
      final folderId = await db.createFolder('Shared Folder');
      await db.saveTermToFolder(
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
        loginUser: User(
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

      expect(await db.getTermsCount(), 1);
      expect((await db.getAllTerms()).single.termWord, 'apple');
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
          loginUser: User(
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
      final folderId = await db.createFolder('Shared Folder');
      await db.saveTermToFolder(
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
        refreshUser: User(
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

      expect(await db.getTermsCount(), 1);
      expect((await db.getAllTerms()).single.termWord, 'apple');
      final savedUser =
          jsonDecode(fakeStorage.values['user_json']!) as Map<String, dynamic>;
      expect(savedUser['username'], 'new_user');
      expect(savedUser['email'], 'new@example.com');
      await authBloc.close();
    });

    test('AuthSessionExpired clears tokens but preserves local SQLite database data', () async {
      final folderId = await db.createFolder('Local Unsynced Folder');
      await db.saveTermToFolder(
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

      expect(await db.getTermsCount(), equals(1));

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
      expect(await db.getTermsCount(), equals(1));
      final folders = await db.getAllFoldersWithTermCount();
      expect(folders.length, equals(1));
    });
  });
}
