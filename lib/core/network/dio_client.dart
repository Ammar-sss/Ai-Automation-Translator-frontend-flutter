import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/auth_interceptor.dart';
import 'package:smart_translator_test/core/network/language_interceptor.dart';
import 'package:smart_translator_test/core/network/network_interceptor.dart';
import 'package:smart_translator_test/core/network/retry_interceptor.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

import '../config/env.dart';
import 'network_cubit.dart';

class DioClient {
  new({
    required SecureStorageService storage,
    NetworkCubit? networkCubit,
    String Function()? getSelectedLanguage,
    void Function()? onUnauthenticated,
    Dio? customDio,
  }) : dio = customDio ?? _createDio(),
       retryDio = _createDio(customDio?.options),
       refreshDio = _createDio(customDio?.options) {
    configureSslPinning(dio);
    configureSslPinning(retryDio);
    configureSslPinning(refreshDio);

    _addRequestInterceptors(
      retryDio,
      storage: storage,
      networkCubit: networkCubit,
      getSelectedLanguage: getSelectedLanguage,
    );
    _addDebugLogger(retryDio);

    _addRequestInterceptors(
      dio,
      storage: storage,
      networkCubit: networkCubit,
      getSelectedLanguage: getSelectedLanguage,
    );
    dio.interceptors.add(
      AuthInterceptor(
        retryDio: retryDio,
        refreshDio: refreshDio,
        storage: storage,
        onUnauthenticated: onUnauthenticated,
      ),
    );
    _addDebugLogger(dio);
  }

  final Dio dio;
  final Dio retryDio;
  final Dio refreshDio;

  static Dio _createDio([BaseOptions? options]) {
    return Dio(
      options ??
          BaseOptions(
            baseUrl: Env.baseUrl,
            connectTimeout: Env.connectTimeout,
            receiveTimeout: Env.receiveTimeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
    );
  }

  void _addRequestInterceptors(
    Dio targetDio, {
    required SecureStorageService storage,
    required NetworkCubit? networkCubit,
    required String Function()? getSelectedLanguage,
  }) {
    targetDio.interceptors.add(RetryInterceptor(dio: targetDio));
    if (networkCubit != null) {
      targetDio.interceptors.add(
        NetworkInterceptor(networkCubit: networkCubit),
      );
    }
    targetDio.interceptors.add(
      LanguageInterceptor(
        storage: storage,
        getSelectedLanguage: getSelectedLanguage,
      ),
    );
  }

  void _addDebugLogger(Dio targetDio) {
    if (kDebugMode && Env.isDevelopment) {
      targetDio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: false,
          responseHeader: true,
          logPrint: (object) {
            debugPrint(PiiRedactor.sanitizeText(object.toString()));
          },
        ),
      );
    }
  }

  /// Creates an [HttpClient] configured with strict SecurityContext-based
  /// certificate pinning when `SSL_CERT_PEM` or `SSL_FINGERPRINT` is supplied.
  ///
  /// IMPORTANT (Rotation & Resilience):
  /// To prevent breaking certificate pinning during auto-renewal (e.g., Render / Let's Encrypt),
  /// pin either an **Intermediate CA certificate** or **SPKI (Subject Public Key Info)** hash
  /// rather than volatile leaf certificates, and always configure a **Primary + Backup pin**
  /// pair separated by commas in `SSL_FINGERPRINT`.
  ///
  /// When `SSL_FINGERPRINT` is set, [SecurityContext(withTrustedRoots: false)]
  /// forces BoringSSL to reject all system/user CAs and invoke
  /// `badCertificateCallback` on every TLS handshake (after verifying server
  /// key possession), enforcing exact hash + host matching against allowed pins.
  static HttpClient createPinnedHttpClient({
    String? baseUrl,
    String? sslFingerprint,
    String? sslCertPem,
  }) {
    final pem = (sslCertPem ?? Env.sslCertPem).trim();
    if (pem.isNotEmpty) {
      final context = SecurityContext();
      context.setTrustedCertificatesBytes(
        utf8.encode(pem.replaceAll(r'\n', '\n')),
      );
      final client = HttpClient(context: context);
      client.badCertificateCallback = (_, _, _) => false;
      return client;
    }

    final rawPins = (sslFingerprint ?? Env.sslFingerprint).trim();
    if (rawPins.isNotEmpty) {
      final allowedPins = rawPins
          .split(',')
          .map((p) => p.trim().toLowerCase().replaceAll(':', ''))
          .where((p) => p.isNotEmpty)
          .toSet();
      final expectedHost = Uri.tryParse(baseUrl ?? Env.baseUrl)?.host
          .toLowerCase();

      // Empty trust store forces verification through pin check on every handshake.
      final context = SecurityContext();
      final client = HttpClient(context: context);
      client.badCertificateCallback = (cert, host, port) {
        if (expectedHost != null &&
            expectedHost.isNotEmpty &&
            host.toLowerCase() != expectedHost) {
          return false;
        }
        final certFingerprint = sha256
            .convert(cert.der)
            .toString()
            .toLowerCase();
        return allowedPins.contains(certFingerprint);
      };
      return client;
    }

    // Default: standard system CA trust store with strict rejection of untrusted certs.
    final client = HttpClient();
    client.badCertificateCallback = (_, _, _) => false;
    return client;
  }

  /// Applies [createPinnedHttpClient] to any [Dio] instance using [IOHttpClientAdapter].
  static void configureSslPinning(Dio targetDio) {
    if (!kIsWeb && targetDio.httpClientAdapter is IOHttpClientAdapter) {
      (targetDio.httpClientAdapter as IOHttpClientAdapter).createHttpClient =
          () => createPinnedHttpClient(baseUrl: targetDio.options.baseUrl);
    }
  }
}
