import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
  static const String _keyFontFamily = 'font_family';
  static const String _keyLocale = 'app_locale';
  static const String _keyUserJson = 'user_json';
  static const String _keyLastUserId = 'last_user_id';
  static const String _keyHasSeenOnboarding = 'has_seen_onboarding';

  // In-memory cache to avoid repeated asynchronous platform-channel/KeyStore reads
  String? _cachedAccessToken;
  String? _cachedRefreshToken;
  String? _cachedLocale;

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

  Future<bool> getIsAdmin() async {
    final val = await _storage.read(key: _keyIsAdmin);
    return val == 'true';
  }

  Future<void> saveTsAdmin(bool isAdmin) async {
    await _storage.write(key: _keyIsAdmin, value: isAdmin.toString());
  }

  Future<String?> getThemeMode() async {
    return await _storage.read(key: _keyThemeMode);
  }

  Future<void> saveThemeMode(String mode) async {
    await _storage.write(key: _keyThemeMode, value: mode);
  }

  Future<String?> getFontFamily() async {
    return await _storage.read(key: _keyFontFamily);
  }

  Future<void> saveFontFamily(String font) async {
    await _storage.write(key: _keyFontFamily, value: font);
  }

  Future<String?> getLocale() async {
    return _cachedLocale ??= await _storage.read(key: _keyLocale);
  }

  Future<void> saveLocale(String locale) async {
    _cachedLocale = locale;
    await _storage.write(key: _keyLocale, value: locale);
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
    final val = await _storage.read(key: _keyHasSeenOnboarding);
    return val == 'true';
  }

  Future<void> setOnboardingSeen() async {
    await _storage.write(key: _keyHasSeenOnboarding, value: 'true');
  }

  static const String _keyPracticedDates = 'practiced_dates_set';

  Future<String?> getPracticedDatesRaw() async {
    return await _storage.read(key: _keyPracticedDates);
  }

  Future<void> savePracticedDatesRaw(String value) async {
    await _storage.write(key: _keyPracticedDates, value: value);
  }
}
