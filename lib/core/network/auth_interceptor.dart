import 'package:dio/dio.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

class AuthInterceptor extends QueuedInterceptor {
  new({
    required this.retryDio,
    required this.refreshDio,
    required this.storage,
    this.onUnauthenticated,
  });

  final Dio retryDio;
  final Dio refreshDio;
  final SecureStorageService storage;
  final void Function()? onUnauthenticated;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isAuthEndpoint =
        options.path.contains(ApiEndpoint.login) ||
        options.path.contains(ApiEndpoint.register) ||
        options.path.contains(ApiEndpoint.verifyCode) ||
        options.path.contains(ApiEndpoint.resendCode) ||
        options.path.contains(ApiEndpoint.forgotPassword) ||
        options.path.contains(ApiEndpoint.resetPassword);

    if (!isAuthEndpoint) {
      final token = await storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only refresh on 401 Unauthorized. 403 Forbidden indicates permission issues, not expired token.
    if (err.response?.statusCode == 401) {
      if (err.requestOptions.path.contains(ApiEndpoint.login)) {
        return handler.next(err);
      }

      if (err.requestOptions.path.contains(ApiEndpoint.refresh)) {
        await storage.clearToken();
        onUnauthenticated?.call();
        return handler.next(err);
      }

      final refreshToken = await storage.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        await storage.clearToken();
        onUnauthenticated?.call();
        return handler.next(err);
      }

      try {
        final response = await refreshDio.post<Map<String, dynamic>>(
          ApiEndpoint.refresh,
          data: {'refreshToken': refreshToken},
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          final resData = response.data;
          final responseData =
              (resData != null && resData['data'] is Map<String, dynamic>)
              ? resData['data'] as Map<String, dynamic>
              : <String, dynamic>{};

          final newAccessToken = responseData['token'] as String? ?? '';
          final newRefreshToken =
              (responseData['refreshToken'] ?? refreshToken) as String;

          await storage.saveToken(newAccessToken, newRefreshToken);

          final originalOptions = err.requestOptions;
          originalOptions.headers['Authorization'] = 'Bearer $newAccessToken';

          final retryResponse = await retryDio.fetch<dynamic>(originalOptions);
          return handler.resolve(retryResponse);
        }
      } on Object {
        await storage.clearToken();
        onUnauthenticated?.call();
        return handler.next(err);
      }
    }
    return handler.next(err);
  }
}
