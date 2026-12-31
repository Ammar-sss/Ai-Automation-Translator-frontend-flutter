import 'package:flutter/foundation.dart';

class Env {
  new _();

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://just-translator.denmarkeast.cloudapp.azure.com',
  );

  static const Duration connectTimeout = Duration(seconds: 40);
  static const Duration receiveTimeout = Duration(seconds: 45);

  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: kReleaseMode ? 'production' : 'development',
  );

  /// Comma-separated SHA-256 certificate DER fingerprints (hex, colons optional).
  static const String sslFingerprint = String.fromEnvironment(
    'SSL_FINGERPRINT',
  );

  /// Optional PEM-encoded certificate(s) for strict SecurityContext pinning.
  static const String sslCertPem = String.fromEnvironment('SSL_CERT_PEM');

  /// Optional Sentry DSN for production crash & error reporting.
  static const String sentryDsn = String.fromEnvironment('SENTRY_DSN');

  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_OIDC_WEB_CLIENT_ID',
  );
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_OIDC_IOS_CLIENT_ID',
  );

  static bool get isProduction => environment == 'production';
  static bool get isDevelopment => environment == 'development';
}
