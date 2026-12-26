import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/retry_interceptor.dart';

import '../config/env.dart';
import 'api_endpoint.dart';
import 'dio_client.dart';

class ServerHealthService {
  new({Dio? dio}) : _dio = dio ?? _createDefaultDio();

  final Dio _dio;

  @disposeMethod
  void dispose() => _dio.close();

  static Dio _createDefaultDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.baseUrl,
        // Bound each probe so the cubit can retry during a cold start.
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: {
          'Accept': 'application/json, application/vnd.spring-boot.actuator.v3+json, */*',
        },
      ),
    );
    DioClient.configureSslPinning(dio);
    dio.interceptors.add(RetryInterceptor(dio: dio));
    return dio;
  }

  /// Returns true if server responds with 200 OK or status UP, otherwise false.
  Future<bool> isServerAlive({CancelToken? cancelToken}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoint.health,
        cancelToken: cancelToken,
      );
      if (response.statusCode == 200) {
        final dataMap = response.data;
        if (dataMap != null) {
          final status = dataMap['status']?.toString().toUpperCase();
          return status == 'UP' || status == null;
        }
        return true;
      }
      return false;
    } on Object catch (e, st) {
      if (e is DioException && CancelToken.isCancel(e)) {
        return false;
      }
      AppLogger.warning('ServerHealthService.isServerAlive failed', e, st);
      return false;
    }
  }
}
