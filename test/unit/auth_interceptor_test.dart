import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/network/auth_interceptor.dart';
import 'package:smart_translator_test/core/network/dio_client.dart';
import 'package:smart_translator_test/core/network/language_interceptor.dart';
import 'package:smart_translator_test/core/network/retry_interceptor.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class MockDio extends Mock implements Dio;

class MockSecureStorageService extends Mock implements SecureStorageService;

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler;

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler;

void main() {
  late MockDio mockDio;
  late MockDio mockRefreshDio;
  late MockSecureStorageService mockStorage;
  late AuthInterceptor interceptor;
  late bool unauthenticatedCalled;

  setUp(() {
    mockDio = MockDio();
    mockRefreshDio = MockDio();
    mockStorage = MockSecureStorageService();
    unauthenticatedCalled = false;

    interceptor = AuthInterceptor(
      retryDio: mockDio,
      refreshDio: mockRefreshDio,
      storage: mockStorage,
      onUnauthenticated: () {
        unauthenticatedCalled = true;
      },
    );
  });

  test('configures persistent replay and refresh clients', () {
    final client = DioClient(storage: mockStorage);
    addTearDown(() {
      client.dio.close(force: true);
      client.retryDio.close(force: true);
      client.refreshDio.close(force: true);
    });

    expect(client.retryDio, isNot(same(client.dio)));
    expect(client.refreshDio, isNot(same(client.dio)));
    expect(
      client.retryDio.interceptors.whereType<RetryInterceptor>(),
      hasLength(1),
    );
    expect(
      client.retryDio.interceptors.whereType<LanguageInterceptor>(),
      hasLength(1),
    );
    expect(client.retryDio.interceptors.whereType<AuthInterceptor>(), isEmpty);
    expect(
      client.refreshDio.interceptors.whereType<AuthInterceptor>(),
      isEmpty,
    );
    expect(
      client.refreshDio.interceptors.whereType<RetryInterceptor>(),
      isEmpty,
    );
    expect(
      client.refreshDio.interceptors.whereType<LanguageInterceptor>(),
      isEmpty,
    );
  });

  group('onRequest', () {
    test('attaches Bearer token to headers for non-auth endpoints', () async {
      when(() => mockStorage.getAccessToken())
          .thenAnswer((_) async => 'valid_access_token');
      final options = RequestOptions(path: '/api/v1/translate');
      final handler = MockRequestInterceptorHandler();

      await interceptor.onRequest(options, handler);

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

        await interceptor.onRequest(options, handler);

        expect(options.headers['Authorization'], isNull);
        verify(() => handler.next(options)).called(1);
      },
    );

    test(
      'does not attach an old Bearer token to social nonce or exchange',
      () async {
        for (final path in [ApiEndpoint.socialNonce, ApiEndpoint.socialLogin]) {
          final options = RequestOptions(path: path);
          final handler = MockRequestInterceptorHandler();

          await interceptor.onRequest(options, handler);

          expect(options.headers['Authorization'], isNull);
          verify(() => handler.next(options)).called(1);
        }
        verifyNever(() => mockStorage.getAccessToken());
      },
    );

    test('keeps the existing Bearer token on identity-link requests', () async {
      when(() => mockStorage.getAccessToken())
          .thenAnswer((_) async => 'existing_access_token');
      final options = RequestOptions(path: ApiEndpoint.socialLink);
      final handler = MockRequestInterceptorHandler();

      await interceptor.onRequest(options, handler);

      expect(options.headers['Authorization'], 'Bearer existing_access_token');
      verify(() => handler.next(options)).called(1);
    });
  });

  group('onError 401 refresh handling', () {
    test('does not refresh or replay a failed social token exchange', () async {
      final requestOptions = RequestOptions(path: ApiEndpoint.socialLogin);
      final error = DioException(
        requestOptions: requestOptions,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 401,
        ),
      );
      final handler = MockErrorInterceptorHandler();

      await interceptor.onError(error, handler);

      verify(() => handler.next(error)).called(1);
      verifyNever(() => mockRefreshDio.post<Map<String, dynamic>>(any()));
    });
    test(
      'refreshes the token and retries through the injected clients',
      () async {
        final requestOptions = RequestOptions(path: '/api/v1/user/profile');
        final refreshRequestOptions = RequestOptions(path: ApiEndpoint.refresh);
        final dioException = DioException(
          requestOptions: requestOptions,
          response: Response(requestOptions: requestOptions, statusCode: 401),
        );
        final refreshResponse = Response<Map<String, dynamic>>(
          requestOptions: refreshRequestOptions,
          statusCode: 200,
          data: {
            'data': {
              'token': 'new_access_token',
              'refreshToken': 'new_refresh_token',
            },
          },
        );
        final retryResponse = Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 200,
        );
        final handler = MockErrorInterceptorHandler();

        when(() => mockStorage.getRefreshToken())
            .thenAnswer((_) async => 'refresh_token');
        when(
          () => mockRefreshDio.post<Map<String, dynamic>>(
            ApiEndpoint.refresh,
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async => refreshResponse);
        when(
          () => mockStorage.saveToken('new_access_token', 'new_refresh_token'),
        ).thenAnswer((_) async {});
        when(() => mockDio.fetch<dynamic>(requestOptions))
            .thenAnswer((_) async => retryResponse);

        await interceptor.onError(dioException, handler);

        expect(
          requestOptions.headers['Authorization'],
          'Bearer new_access_token',
        );
        verify(
          () => mockRefreshDio.post<Map<String, dynamic>>(
            ApiEndpoint.refresh,
            data: {'refreshToken': 'refresh_token'},
          ),
        ).called(1);
        verify(() => mockDio.fetch<dynamic>(requestOptions)).called(1);
        verify(() => handler.resolve(retryResponse)).called(1);
        expect(unauthenticatedCalled, isFalse);
      },
    );

    test('does not expire the session for a rejected login', () async {
      final requestOptions = RequestOptions(path: ApiEndpoint.login);
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final handler = MockErrorInterceptorHandler();

      await interceptor.onError(dioException, handler);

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

      await interceptor.onError(dioException, handler);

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

        await interceptor.onError(dioException, handler);

        expect(unauthenticatedCalled, isTrue);
        verify(() => mockStorage.clearToken()).called(1);
        verify(() => handler.next(dioException)).called(1);
      },
    );

    test(
      'does not clear session when replayed request fails with 404 or 500',
      () async {
        final requestOptions = RequestOptions(path: '/api/v1/vocabulary/match');
        final refreshRequestOptions = RequestOptions(path: ApiEndpoint.refresh);
        final dioException = DioException(
          requestOptions: requestOptions,
          response: Response(requestOptions: requestOptions, statusCode: 401),
        );
        final refreshResponse = Response<Map<String, dynamic>>(
          requestOptions: refreshRequestOptions,
          statusCode: 200,
          data: {
            'data': {
              'token': 'new_access_token',
              'refreshToken': 'new_refresh_token',
            },
          },
        );
        final retryException = DioException(
          requestOptions: requestOptions,
          response: Response(requestOptions: requestOptions, statusCode: 404),
        );
        final handler = MockErrorInterceptorHandler();

        when(() => mockStorage.getRefreshToken())
            .thenAnswer((_) async => 'refresh_token');
        when(
          () => mockRefreshDio.post<Map<String, dynamic>>(
            ApiEndpoint.refresh,
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async => refreshResponse);
        when(
          () => mockStorage.saveToken('new_access_token', 'new_refresh_token'),
        ).thenAnswer((_) async {});
        when(() => mockDio.fetch<dynamic>(requestOptions))
            .thenThrow(retryException);

        await interceptor.onError(dioException, handler);

        expect(unauthenticatedCalled, isFalse);
        verifyNever(() => mockStorage.clearToken());
        verify(() => handler.next(retryException)).called(1);
      },
    );

    test('does not clear session when refresh fails with 500 server error or timeout', () async {
      final requestOptions = RequestOptions(path: '/api/v1/user/profile');
      final refreshRequestOptions = RequestOptions(path: ApiEndpoint.refresh);
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final refreshException = DioException(
        requestOptions: refreshRequestOptions,
        response: Response(
          requestOptions: refreshRequestOptions,
          statusCode: 500,
        ),
      );
      final handler = MockErrorInterceptorHandler();

      when(() => mockStorage.getRefreshToken())
          .thenAnswer((_) async => 'refresh_token');
      when(
        () => mockRefreshDio.post<Map<String, dynamic>>(
          ApiEndpoint.refresh,
          data: any(named: 'data'),
        ),
      ).thenThrow(refreshException);

      await interceptor.onError(dioException, handler);

      expect(unauthenticatedCalled, isFalse);
      verifyNever(() => mockStorage.clearToken());
      verify(() => handler.next(refreshException)).called(1);
    });

    test('clears session when refresh fails with 401 or 400', () async {
      final requestOptions = RequestOptions(path: '/api/v1/user/profile');
      final refreshRequestOptions = RequestOptions(path: ApiEndpoint.refresh);
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final refreshException = DioException(
        requestOptions: refreshRequestOptions,
        response: Response(
          requestOptions: refreshRequestOptions,
          statusCode: 401,
        ),
      );
      final handler = MockErrorInterceptorHandler();

      when(() => mockStorage.getRefreshToken())
          .thenAnswer((_) async => 'refresh_token');
      when(
        () => mockRefreshDio.post<Map<String, dynamic>>(
          ApiEndpoint.refresh,
          data: any(named: 'data'),
        ),
      ).thenThrow(refreshException);
      when(() => mockStorage.clearToken()).thenAnswer((_) async {});

      await interceptor.onError(dioException, handler);

      expect(unauthenticatedCalled, isTrue);
      verify(() => mockStorage.clearToken()).called(1);
      verify(() => handler.next(refreshException)).called(1);
    });

    test('replays request directly without second refresh if token was already refreshed by another queued request', () async {
      final requestOptions = RequestOptions(
        path: '/api/v1/vocabulary',
        headers: {'Authorization': 'Bearer old_token'},
      );
      final dioException = DioException(
        requestOptions: requestOptions,
        response: Response(requestOptions: requestOptions, statusCode: 401),
      );
      final retryResponse = Response<dynamic>(
        requestOptions: requestOptions,
        statusCode: 200,
      );
      final handler = MockErrorInterceptorHandler();

      when(() => mockStorage.getAccessToken())
          .thenAnswer((_) async => 'already_refreshed_new_token');
      when(() => mockDio.fetch<dynamic>(requestOptions))
          .thenAnswer((_) async => retryResponse);

      await interceptor.onError(dioException, handler);

      expect(
        requestOptions.headers['Authorization'],
        'Bearer already_refreshed_new_token',
      );
      verifyNever(
        () => mockRefreshDio.post<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
        ),
      );
      verify(() => mockDio.fetch<dynamic>(requestOptions)).called(1);
      verify(() => handler.resolve(retryResponse)).called(1);
      expect(unauthenticatedCalled, isFalse);
    });
  });
}
