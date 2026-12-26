import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/network/language_interceptor.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class MockSecureStorageService extends Mock implements SecureStorageService;

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler;

void main() {
  group('LanguageInterceptor.normalizeLanguageCode', () {
    test('normalizes null or empty code to en', () {
      expect(LanguageInterceptor.normalizeLanguageCode(null), 'en');
      expect(LanguageInterceptor.normalizeLanguageCode(''), 'en');
      expect(LanguageInterceptor.normalizeLanguageCode('   '), 'en');
    });

    test('normalizes Kurdish variants (krd, ckb, ku) to krd for messages_krd.properties', () {
      expect(LanguageInterceptor.normalizeLanguageCode('krd'), 'krd');
      expect(LanguageInterceptor.normalizeLanguageCode('ckb'), 'krd');
      expect(LanguageInterceptor.normalizeLanguageCode('ku'), 'krd');
      expect(LanguageInterceptor.normalizeLanguageCode('ckb_IQ'), 'krd');
      expect(LanguageInterceptor.normalizeLanguageCode('ku_TR'), 'krd');
    });

    test('normalizes Arabic variants to ar', () {
      expect(LanguageInterceptor.normalizeLanguageCode('ar'), 'ar');
      expect(LanguageInterceptor.normalizeLanguageCode('ar_SA'), 'ar');
      expect(LanguageInterceptor.normalizeLanguageCode('AR'), 'ar');
    });

    test('normalizes English variants to en', () {
      expect(LanguageInterceptor.normalizeLanguageCode('en'), 'en');
      expect(LanguageInterceptor.normalizeLanguageCode('en_US'), 'en');
      expect(LanguageInterceptor.normalizeLanguageCode('EN'), 'en');
    });
  });

  group('LanguageInterceptor onRequest', () {
    test('attaches Accept-Language header using getSelectedLanguage', () async {
      final interceptor = LanguageInterceptor(getSelectedLanguage: () => 'ckb');
      final options = RequestOptions(path: '/api/v1/translate');
      final handler = MockRequestInterceptorHandler();

      await interceptor.onRequest(options, handler);

      expect(options.headers['Accept-Language'], 'krd');
      verify(() => handler.next(options)).called(1);
    });

    test(
      'reads the selected language from the callback for each request',
      () async {
        var selectedLanguage = 'ar';
        final interceptor = LanguageInterceptor(
          getSelectedLanguage: () => selectedLanguage,
        );
        final options = RequestOptions(path: '/api/v1/translate');
        final handler = MockRequestInterceptorHandler();

        await interceptor.onRequest(options, handler);

        expect(options.headers['Accept-Language'], 'ar');
        verify(() => handler.next(options)).called(1);

        selectedLanguage = 'fr';
        final nextOptions = RequestOptions(path: '/api/v1/translate');
        final nextHandler = MockRequestInterceptorHandler();
        await interceptor.onRequest(nextOptions, nextHandler);

        expect(nextOptions.headers['Accept-Language'], 'fr');
        verify(() => nextHandler.next(nextOptions)).called(1);
      },
    );

    test(
      'attaches Accept-Language header using SecureStorageService',
      () async {
        final mockStorage = MockSecureStorageService();
        when(mockStorage.getLocale).thenAnswer((_) async => 'krd');

        final interceptor = LanguageInterceptor(storage: mockStorage);
        final options = RequestOptions(path: '/api/v1/translate');
        final handler = MockRequestInterceptorHandler();

        await interceptor.onRequest(options, handler);

        expect(options.headers['Accept-Language'], 'krd');
        verify(() => handler.next(options)).called(1);
      },
    );
  });
}
