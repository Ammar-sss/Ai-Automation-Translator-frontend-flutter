import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/network/auth_interceptor.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class MockDio extends Mock implements Dio;

class MockSecureStorageService extends Mock implements SecureStorageService;

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler;

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler;

void main() {
  late MockDio mockDio;
  late MockSecureStorageService mockStorage;
  late AuthInterceptor interceptor;
  late bool unauthenticatedCalled;

  setUp(() {
    mockDio = MockDio();
    mockStorage = MockSecureStorageService();
    unauthenticatedCalled = false;

    interceptor = AuthInterceptor(
      dio: mockDio,
      storage: mockStorage,
      onUnauthenticated: () {
        unauthenticatedCalled = true;
      },
    );
  });

  group('onRequest', () {
    test('attaches Bearer token to headers for non-auth endpoints', () async {
      when(() => mockStorage.getAccessToken())
          .thenAnswer((_) async => 'valid_access_token');
      final options = RequestOptions(path: '/api/v1/translate');
      final handler = MockRequestInterceptorHandler();

      interceptor.onRequest(options, handler);
      await Future<void>.delayed(Duration.zero);

      expect(options.headers['Authorization'], 'Bearer valid_access_token');
      verify(() => handler.next(options)).called(1);
    });

    test(
      'does not attach Bearer token to login or register endpoints',
      () async {
        when(() => mockStorage.getAccessToken())
            .thenAnswer((_) async => 'valid_access_token');
        final options = RequestOptions(path: ApiEndpoint.login);
        final handler = MockRequestInterceptorHandler();

        interceptor.onRequest(options, handler);
        await Future<void>.delayed(Duration.zero);

        expect(options.headers['Authorization'], isNull);
        verify(() => handler.next(options)).called(1);
      },
    );
  });

  group('onError 401 refresh handling', () {
    test('does not expire the session for a rejected login', () async {
      final requestOptions = RequestOptions(path: ApiEndpoint.login);
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final handler = MockErrorInterceptorHandler();

      interceptor.onError(dioException, handler);
      await Future<void>.delayed(Duration.zero);

      expect(unauthenticatedCalled, isFalse);
      verifyNever(() => mockStorage.clearToken());
      verify(() => handler.next(dioException)).called(1);
    });

    test('triggers onUnauthenticated and clears token when 401 on /refresh endpoint', () async {
      final requestOptions = RequestOptions(path: ApiEndpoint.refresh);
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final handler = MockErrorInterceptorHandler();

      when(() => mockStorage.clearToken()).thenAnswer((_) async {});

      interceptor.onError(dioException, handler);
      await Future<void>.delayed(Duration.zero);

      expect(unauthenticatedCalled, isTrue);
      verify(() => mockStorage.clearToken()).called(1);
      verify(() => handler.next(dioException)).called(1);
    });

    test(
      'triggers onUnauthenticated when no refresh token is stored',
      () async {
        final requestOptions = RequestOptions(path: '/api/v1/user/profile');
        final dioException = DioException(
          requestOptions: requestOptions,
          response: Response(requestOptions: requestOptions, statusCode: 401),
        );
        final handler = MockErrorInterceptorHandler();

        when(() => mockStorage.getRefreshToken()).thenAnswer((_) async => null);
        when(() => mockStorage.clearToken()).thenAnswer((_) async {});

        interceptor.onError(dioException, handler);
        await Future<void>.delayed(Duration.zero);

        expect(unauthenticatedCalled, isTrue);
        verify(() => mockStorage.clearToken()).called(1);
        verify(() => handler.next(dioException)).called(1);
      },
    );
  });
}
