import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/auth_interceptor.dart';
import 'package:smart_translator_test/core/network/network_interceptor.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';

import '../config/env.dart';
import 'network_cubit.dart';

class DioClient {
  final Dio dio;

  DioClient({
    required SecureStorageService storage,
    NetworkCubit? networkCubit,
    void Function()? onUnauthenticated,
    Dio? customDio,
  }) : dio =
           customDio ??
           Dio(
             BaseOptions(
               baseUrl: Env.baseUrl,
               connectTimeout: Env.connectTimeout,
               receiveTimeout: Env.receiveTimeout,
               headers: {
                 "Content-Type": "application/json",
                 "Accept": "application/json",
               },
             ),
           ) {
    configureSslPinning(dio);

    if (networkCubit != null) {
      dio.interceptors.add(NetworkInterceptor(networkCubit: networkCubit));
    }

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        storage: storage,
        onUnauthenticated: onUnauthenticated,
      ),
    );

    if (kDebugMode && Env.isDevelopment) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: false,
          responseHeader: true,
          error: true,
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
      final context = SecurityContext(withTrustedRoots: false);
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
      final context = SecurityContext(withTrustedRoots: false);
      final client = HttpClient(context: context);
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) {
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
