import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage;

void main() {
  group('Auth Security & Token Storage Tests', () {
    late MockFlutterSecureStorage mockStorage;
    late SecureStorageService secureStorageService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      mockStorage = MockFlutterSecureStorage();
      secureStorageService = SecureStorageService(storage: mockStorage);
    });

    test(
      'saveToken encrypts and stores access and refresh tokens securely',
      () async {
        when(
          () => mockStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async {});

        await secureStorageService.saveToken(
          'secure_access_token',
          'secure_refresh_token',
        );

        verify(
          () => mockStorage.write(
            key: 'access_token',
            value: 'secure_access_token',
          ),
        ).called(1);
        verify(
          () => mockStorage.write(
            key: 'refresh_token',
            value: 'secure_refresh_token',
          ),
        ).called(1);
      },
    );

    test('clearToken securely wipes tokens and user sessions', () async {
      when(() => mockStorage.read(key: any(named: 'key')))
          .thenAnswer((_) async => null);
      when(() => mockStorage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await secureStorageService.clearToken();

      verify(() => mockStorage.delete(key: 'refresh_token')).called(1);
      verify(() => mockStorage.delete(key: 'access_token')).called(1);
      verify(() => mockStorage.delete(key: 'is_admin')).called(1);
      verify(() => mockStorage.delete(key: 'user_json')).called(1);
    });
  });
}
