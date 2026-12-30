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
        options.path.contains(ApiEndpoint.resetPassword) ||
        options.path == ApiEndpoint.socialNonce ||
        options.path == ApiEndpoint.socialLogin;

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
      if (err.requestOptions.path.contains(ApiEndpoint.login) ||
          err.requestOptions.path == ApiEndpoint.socialNonce ||
          err.requestOptions.path == ApiEndpoint.socialLogin) {
        return handler.next(err);
      }

      if (err.requestOptions.path.contains(ApiEndpoint.refresh)) {
        await storage.clearToken();
        onUnauthenticated?.call();
        return handler.next(err);
      }

      final sent = err.requestOptions.headers['Authorization'];
      final current = sent == null ? null : await storage.getAccessToken();
      final alreadyRefreshed =
          current != null && current.isNotEmpty && sent != 'Bearer $current';

      final String token;
      if (alreadyRefreshed) {
        token = current;
      } else {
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

          final resData = response.data;
          final responseData =
              (resData != null && resData['data'] is Map<String, dynamic>)
              ? resData['data'] as Map<String, dynamic>
              : <String, dynamic>{};

          final newAccessToken = responseData['token'] as String? ?? '';
          final newRefreshToken =
              (responseData['refreshToken'] ?? refreshToken) as String;

          if (newAccessToken.isEmpty) {
            throw DioException(
              requestOptions: response.requestOptions,
              response: response,
              error: 'Token missing in refresh response',
            );
          }

          await storage.saveToken(newAccessToken, newRefreshToken);
          token = newAccessToken;
        } on DioException catch (e) {
          final code = e.response?.statusCode;
          if (code == 400 || code == 401 || code == 403) {
            await storage.clearToken();
            onUnauthenticated?.call();
          }
          return handler.next(e);
        } on Object {
          return handler.next(err);
        }
      }

      try {
        err.requestOptions.headers['Authorization'] = 'Bearer $token';
        return handler.resolve(
          await retryDio.fetch<dynamic>(err.requestOptions),
        );
      } on DioException catch (e) {
        return handler.next(e);
      } on Object {
        return handler.next(err);
      }
    }
    return handler.next(err);
  }
}
