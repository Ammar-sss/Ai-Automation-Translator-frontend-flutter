import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/network/retry_interceptor.dart';

class _SequenceAdapter implements HttpClientAdapter {
  new(this.responses);

  final List<Object> responses;
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    final nextResponse = responses.removeAt(0);
    if (nextResponse is DioExceptionType) {
      throw DioException(requestOptions: options, type: nextResponse);
    }
    return ResponseBody.fromString('', nextResponse as int);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('retries GET requests after 503 with bounded attempts', () async {
    final adapter = _SequenceAdapter([503, 200]);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      RetryInterceptor(dio: dio, initialDelay: Duration.zero),
    );

    await dio.get<void>('/terms');

    expect(adapter.requestCount, 2);
    dio.close();

    final exhaustedAdapter = _SequenceAdapter([503, 503, 503, 503]);
    final exhaustedDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    exhaustedDio.httpClientAdapter = exhaustedAdapter;
    exhaustedDio.interceptors.add(
      RetryInterceptor(dio: exhaustedDio, initialDelay: Duration.zero),
    );

    await expectLater(
      exhaustedDio.get<void>('/terms'),
      throwsA(isA<DioException>()),
    );
    expect(exhaustedAdapter.requestCount, 4);
    exhaustedDio.close();
  });

  test('retries timeouts but does not retry POST requests', () async {
    final timeoutAdapter = _SequenceAdapter([
      DioExceptionType.receiveTimeout,
      200,
    ]);
    final retryingDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    retryingDio.httpClientAdapter = timeoutAdapter;
    retryingDio.interceptors.add(
      RetryInterceptor(dio: retryingDio, initialDelay: Duration.zero),
    );

    await retryingDio.get<void>('/terms');
    expect(timeoutAdapter.requestCount, 2);
    retryingDio.close();

    final postAdapter = _SequenceAdapter([503]);
    final postDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    postDio.httpClientAdapter = postAdapter;
    postDio.interceptors.add(
      RetryInterceptor(dio: postDio, initialDelay: Duration.zero),
    );

    await expectLater(
      postDio.post<void>('/terms'),
      throwsA(isA<DioException>()),
    );
    expect(postAdapter.requestCount, 1);
    postDio.close();
  });
}
