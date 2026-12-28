import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  new({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  final FlutterSecureStorage _storage;

  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyIsAdmin = 'is_admin';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyLocale = 'app_locale';
  static const String _keyUserJson = 'user_json';
  static const String _keyLastUserId = 'last_user_id';
  static const String _keyHasSeenOnboarding = 'has_seen_onboarding';
  static const String _keyPracticedDates = 'practiced_dates_set';
  static const List<String> _stringPreferenceKeys = [
    _keyThemeMode,
    _keyLocale,
    _keyPracticedDates,
  ];

  // In-memory cache to avoid repeated asynchronous platform-channel/KeyStore reads
  String? _cachedAccessToken;
  String? _cachedRefreshToken;
  String? _cachedLocale;
  Future<void>? _preferenceMigration;

  Future<void> _migrateLegacyPreferences() =>
      _preferenceMigration ??= _performPreferenceMigration();

  Future<void> _performPreferenceMigration() async {
    final preferences = await SharedPreferences.getInstance();
    for (final key in _stringPreferenceKeys) {
      final legacyValue = await _storage.read(key: key);
      if (!preferences.containsKey(key) && legacyValue != null) {
        final saved = await preferences.setString(key, legacyValue);
        if (!saved) continue;
      }
      await _storage.delete(key: key);
    }

    final legacyOnboardingValue = await _storage.read(
      key: _keyHasSeenOnboarding,
    );
    if (!preferences.containsKey(_keyHasSeenOnboarding) &&
        legacyOnboardingValue != null) {
      final saved = await preferences.setBool(
        _keyHasSeenOnboarding,
        legacyOnboardingValue == 'true',
      );
      if (!saved) return;
    }
    await _storage.delete(key: _keyHasSeenOnboarding);
  }

  Future<void> saveToken(String accessToken, String refreshToken) async {
    _cachedAccessToken = accessToken;
    _cachedRefreshToken = refreshToken;
    await Future.wait([
      _storage.write(key: _keyAccessToken, value: accessToken),
      _storage.write(key: _keyRefreshToken, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() async {
    return _cachedAccessToken ??= await _storage.read(key: _keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    return _cachedRefreshToken ??= await _storage.read(key: _keyRefreshToken);
  }

  Future<bool> hasAccessToken() async {
    if (_cachedAccessToken != null && _cachedAccessToken!.isNotEmpty) {
      return true;
    }
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearToken() async {
    _cachedAccessToken = null;
    _cachedRefreshToken = null;
    await Future.wait([
      _storage.delete(key: _keyRefreshToken),
      _storage.delete(key: _keyAccessToken),
      _storage.delete(key: _keyIsAdmin),
      _storage.delete(key: _keyUserJson),
    ]);
  }

  Future<void> clearPracticedDates() async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.remove(_keyPracticedDates),
      _storage.delete(key: _keyPracticedDates),
    ]);
  }

  Future<bool> getIsAdmin() async {
    final val = await _storage.read(key: _keyIsAdmin);
    return val == 'true';
  }

  Future<void> saveIsAdmin(bool isAdmin) async {
    await _storage.write(key: _keyIsAdmin, value: isAdmin.toString());
  }

  Future<String?> getThemeMode() async {
    await _migrateLegacyPreferences();
    return (await SharedPreferences.getInstance()).getString(_keyThemeMode);
  }

  Future<void> saveThemeMode(String mode) async {
    await _migrateLegacyPreferences();
    await (await SharedPreferences.getInstance()).setString(
      _keyThemeMode,
      mode,
    );
  }

  Future<String?> getLocale() async {
    return _cachedLocale ??= await _getStringPreference(_keyLocale);
  }

  Future<void> saveLocale(String locale) async {
    _cachedLocale = locale;
    await _setStringPreference(_keyLocale, locale);
  }

  Future<void> saveUserJson(String userJson) async {
    await _storage.write(key: _keyUserJson, value: userJson);
  }

  Future<String?> getUserJson() async {
    return await _storage.read(key: _keyUserJson);
  }

  Future<void> clearUser() async {
    await _storage.delete(key: _keyUserJson);
  }

  Future<int?> getLastUserId() async {
    final val = await _storage.read(key: _keyLastUserId);
    if (val != null) return int.tryParse(val);
    return null;
  }

  Future<void> saveLastUserId(int id) async {
    await _storage.write(key: _keyLastUserId, value: id.toString());
  }

  Future<void> clearLastUserId() async {
    await _storage.delete(key: _keyLastUserId);
  }

  Future<bool> hasSeenOnboarding() async {
    await _migrateLegacyPreferences();
    return (await SharedPreferences.getInstance()).getBool(
          _keyHasSeenOnboarding,
        ) ??
        false;
  }

  Future<void> setOnboardingSeen() async {
    await _migrateLegacyPreferences();
    await (await SharedPreferences.getInstance()).setBool(
      _keyHasSeenOnboarding,
      true,
    );
  }

  Future<String?> getPracticedDatesRaw() async {
    return await _getStringPreference(_keyPracticedDates);
  }

  Future<void> savePracticedDatesRaw(String value) async {
    await _setStringPreference(_keyPracticedDates, value);
  }

  Future<String?> _getStringPreference(String key) async {
    await _migrateLegacyPreferences();
    return (await SharedPreferences.getInstance()).getString(key);
  }

  Future<void> _setStringPreference(String key, String value) async {
    await _migrateLegacyPreferences();
    await (await SharedPreferences.getInstance()).setString(key, value);
  }
}
