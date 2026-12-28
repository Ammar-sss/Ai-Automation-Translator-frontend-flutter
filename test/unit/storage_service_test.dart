import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> values = {};
  int readCount = 0;
  int writeCount = 0;
  int deleteCount = 0;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    readCount++;
    return values[key];
  }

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
    writeCount++;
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
    deleteCount++;
    values.remove(key);
  }
}

void main() {
  group('SecureStorageService Performance Cache Tests', () {
    late FakeSecureStorage fakeStorage;
    late SecureStorageService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      fakeStorage = FakeSecureStorage();
      service = SecureStorageService(storage: fakeStorage);
    });

    test('saveToken populates in-memory cache and avoids disk read', () async {
      await service.saveToken('access_123', 'refresh_456');

      // The write was dispatched to underlying storage
      expect(fakeStorage.writeCount, 2);

      // Subsequent getAccessToken should read from cache directly without calling storage.read
      final token = await service.getAccessToken();
      expect(token, 'access_123');
      expect(
        fakeStorage.readCount,
        0,
        reason: 'Cache hit should not trigger disk/keystore read',
      );

      final refreshToken = await service.getRefreshToken();
      expect(refreshToken, 'refresh_456');
      expect(
        fakeStorage.readCount,
        0,
        reason: 'Cache hit should not trigger disk/keystore read',
      );
    });

    test('hasAccessToken uses in-memory cache without storage.read', () async {
      await service.saveToken('access_123', 'refresh_456');

      final hasToken = await service.hasAccessToken();
      expect(hasToken, isTrue);
      expect(fakeStorage.readCount, 0);
    });

    test('clearToken invalidates in-memory cache', () async {
      await service.saveToken('access_123', 'refresh_456');
      await service.clearToken();

      expect(await service.hasAccessToken(), isFalse);
      expect(await service.getAccessToken(), isNull);
    });

    test(
      'theme preferences use shared preferences instead of secure storage',
      () async {
        await service.saveThemeMode('dark');

        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getString('theme_mode'), 'dark');
        expect(fakeStorage.values, isNot(contains('theme_mode')));
      },
    );

    test('migrates locale, onboarding, and practiced dates', () async {
      fakeStorage.values['app_locale'] = 'ar';
      fakeStorage.values['has_seen_onboarding'] = 'true';
      fakeStorage.values['practiced_dates_set'] = '2026-12-26';

      expect(await service.getLocale(), 'ar');
      expect(await service.hasSeenOnboarding(), isTrue);
      expect(await service.getPracticedDatesRaw(), '2026-12-26');

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('app_locale'), 'ar');
      expect(preferences.getBool('has_seen_onboarding'), isTrue);
      expect(preferences.getString('practiced_dates_set'), '2026-12-26');
      expect(fakeStorage.values, isNot(contains('app_locale')));
      expect(fakeStorage.values, isNot(contains('has_seen_onboarding')));
      expect(fakeStorage.values, isNot(contains('practiced_dates_set')));
    });

    test(
      'clearPracticedDates removes practiced dates from shared preferences',
      () async {
        await service.savePracticedDatesRaw('2026-12-26');
        fakeStorage.values['practiced_dates_set'] = 'legacy-date';

        await service.clearPracticedDates();

        expect(await service.getPracticedDatesRaw(), isNull);
        expect(fakeStorage.values, isNot(contains('practiced_dates_set')));
      },
    );

    test('saveIsAdmin keeps the admin flag in secure storage', () async {
      await service.saveIsAdmin(true);

      expect(fakeStorage.values['is_admin'], 'true');
    });
  });
}
