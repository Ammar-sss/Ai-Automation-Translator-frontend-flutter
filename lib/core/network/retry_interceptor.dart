import 'dart:async';

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  new({
    required this.dio,
    this.maxRetries = 3,
    this.initialDelay = const Duration(seconds: 1),
  });

  final Dio dio;
  final int maxRetries;
  final Duration initialDelay;

  static const _retryCountKey = 'transient_retry_count';

  bool _isRetryable(DioException error) {
    if (error.requestOptions.method.toUpperCase() != 'GET') return false;

    return error.response?.statusCode == 503 ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout;
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    unawaited(_retry(err, handler));
  }

  Future<void> _retry(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final options = error.requestOptions;
    final retryCount = options.extra[_retryCountKey] as int? ?? 0;
    if (retryCount >= maxRetries ||
        !_isRetryable(error) ||
        options.cancelToken?.isCancelled == true) {
      handler.next(error);
      return;
    }

    await Future<void>.delayed(initialDelay * (1 << retryCount));
    if (options.cancelToken?.isCancelled == true) {
      handler.next(
        DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: 'Request cancelled during retry delay.',
        ),
      );
      return;
    }

    options.extra[_retryCountKey] = retryCount + 1;
    try {
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    } on Object catch (retryError) {
      handler.next(DioException(requestOptions: options, error: retryError));
    }
  }
}
