import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:smart_translator_test/core/config/env.dart';

/// Sanitizes logs, network payloads, and crash reports to prevent leaking
/// credentials, tokens, or personally identifiable information (PII).
class PiiRedactor {
  PiiRedactor._();

  static const String redacted = '[REDACTED]';

  static final Set<String> _sensitiveKeys = {
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'x-auth-token',
    'password',
    'confirmpassword',
    'newpassword',
    'currentpassword',
    'token',
    'accesstoken',
    'access_token',
    'refreshtoken',
    'refresh_token',
    'secret',
    'email',
    'code',
  };

  static final RegExp _bearerRegex = RegExp(
    r'(Bearer\s+)[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _jwtRegex = RegExp(
    r'eyJ[A-Za-z0-9\-_]+\.eyJ[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+',
  );
  static final RegExp _emailRegex = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  static final RegExp _jsonSensitiveFieldRegex = RegExp(
    r'''(["']?(?:password|confirmPassword|token|accessToken|access_token|refreshToken|refresh_token|authorization|secret|email|code)["']?\s*[:=]\s*)(?:"[^"]*"|'[^']*'|[^\s,}\]]+)''',
    caseSensitive: false,
  );

  static bool isSensitiveKey(String key) {
    final normalized = key
        .trim()
        .toLowerCase()
        .replaceAll('-', '')
        .replaceAll('_', '');
    if (_sensitiveKeys.contains(key.trim().toLowerCase())) return true;
    return normalized.contains('password') ||
        normalized.contains('token') ||
        normalized.contains('secret') ||
        normalized == 'authorization' ||
        normalized == 'cookie' ||
        normalized == 'setcookie' ||
        normalized == 'email';
  }

  /// Redacts bearer tokens, JWTs, emails, and sensitive JSON/header key-values.
  static String sanitizeText(String input) {
    var result = input.replaceAllMapped(
      _bearerRegex,
      (m) => '${m.group(1)}$redacted',
    );
    result = result.replaceAll(_jwtRegex, redacted);
    result = result.replaceAllMapped(
      _jsonSensitiveFieldRegex,
      (m) => '${m.group(1)}"$redacted"',
    );
    result = result.replaceAll(_emailRegex, redacted);
    return result;
  }

  /// Recursively sanitizes maps and lists before attaching to telemetry.
  static dynamic sanitizeValue(dynamic value) {
    if (value is Map) {
      return value.map((k, v) {
        final keyStr = k.toString();
        if (isSensitiveKey(keyStr)) {
          return MapEntry(keyStr, redacted);
        }
        return MapEntry(keyStr, sanitizeValue(v));
      });
    }
    if (value is List) {
      return value.map(sanitizeValue).toList();
    }
    if (value is String) {
      return sanitizeText(value);
    }
    return value;
  }
}

/// Centralized application logger that redacts PII and forwards errors to
/// [ErrorReporter] instead of silently swallowing failures.
class AppLogger {
  AppLogger._();

  static void info(String message) {
    if (kDebugMode) {
      debugPrint('[INFO] ${PiiRedactor.sanitizeText(message)}');
    }
  }

  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    final safeMessage = PiiRedactor.sanitizeText(message);
    final safeError = error != null
        ? ' | ${PiiRedactor.sanitizeText(error.toString())}'
        : '';
    if (kDebugMode) {
      debugPrint('[WARN] $safeMessage$safeError');
    }
    if (Sentry.isEnabled) {
      Sentry.addBreadcrumb(
        Breadcrumb(
          message: '$safeMessage$safeError',
          level: SentryLevel.warning,
        ),
      );
    }
  }

  static void error(String context, Object error, [StackTrace? stackTrace]) {
    final safeContext = PiiRedactor.sanitizeText(context);
    final safeError = PiiRedactor.sanitizeText(error.toString());
    if (kDebugMode) {
      debugPrint('[ERROR] $safeContext: $safeError');
    }
    unawaited(
      ErrorReporter.recordError(error, stackTrace, context: safeContext),
    );
  }
}

/// Configures global Flutter/platform error boundaries and Sentry reporting.
class ErrorReporter {
  ErrorReporter._();

  static bool get isSentryConfigured => Env.sentryDsn.trim().isNotEmpty;

  /// Installs global `FlutterError.onError` and `PlatformDispatcher.instance.onError`
  /// boundaries and initializes Sentry when `SENTRY_DSN` is configured.
  static Future<void> init({required Future<void> Function() appRunner}) async {
    _installGlobalErrorHandlers();

    if (isSentryConfigured) {
      await SentryFlutter.init((options) {
        options.dsn = Env.sentryDsn.trim();
        options.environment = Env.environment;
        options.sendDefaultPii = false;
        options.tracesSampleRate = Env.isProduction ? 0.1 : 1.0;
        options.beforeSend = _beforeSend;
        options.beforeBreadcrumb = _beforeBreadcrumb;
      }, appRunner: appRunner);
    } else {
      await appRunner();
    }
  }

  static void _installGlobalErrorHandlers() {
    FlutterError.onError = (FlutterErrorDetails details) {
      if (kDebugMode) {
        FlutterError.presentError(details);
      }
      unawaited(
        recordError(
          details.exception,
          details.stack,
          context: details.context?.toDescription(),
        ),
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      if (kDebugMode) {
        debugPrint(
          '[UNCAUGHT] ${PiiRedactor.sanitizeText(error.toString())}\n$stack',
        );
      }
      unawaited(recordError(error, stack, context: 'PlatformDispatcher'));
      return true;
    };
  }

  static Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? context,
  }) async {
    if (!Sentry.isEnabled) return;
    await Sentry.captureException(
      PiiRedactor.sanitizeText(error.toString()),
      stackTrace: stackTrace,
      withScope: (scope) {
        if (context != null && context.isNotEmpty) {
          scope.setTag('error_context', PiiRedactor.sanitizeText(context));
        }
      },
    );
  }

  static FutureOr<SentryEvent?> _beforeSend(SentryEvent event, Hint hint) {
    event.user = null;

    if (event.message?.formatted != null) {
      event.message = SentryMessage(
        PiiRedactor.sanitizeText(event.message!.formatted),
      );
    }

    final req = event.request;
    if (req != null) {
      req.cookies = null;
      req.headers = req.headers.map(
        (k, v) => MapEntry(
          k,
          PiiRedactor.isSensitiveKey(k)
              ? PiiRedactor.redacted
              : PiiRedactor.sanitizeText(v),
        ),
      );
      if (req.queryString != null) {
        req.queryString = PiiRedactor.sanitizeText(req.queryString!);
      }
      event.request = SentryRequest(
        url: req.url,
        method: req.method,
        queryString: req.queryString,
        cookies: null,
        fragment: req.fragment,
        apiTarget: req.apiTarget,
        data: PiiRedactor.sanitizeValue(req.data),
        headers: req.headers,
        env: req.env,
      );
    }

    final exceptions = event.exceptions;
    if (exceptions != null) {
      for (final ex in exceptions) {
        if (ex.value != null) {
          ex.value = PiiRedactor.sanitizeText(ex.value!);
        }
      }
    }

    return event;
  }

  static Breadcrumb? _beforeBreadcrumb(Breadcrumb? breadcrumb, Hint hint) {
    if (breadcrumb == null) return null;
    if (breadcrumb.message != null) {
      breadcrumb.message = PiiRedactor.sanitizeText(breadcrumb.message!);
    }
    if (breadcrumb.data != null) {
      breadcrumb.data = Map<String, dynamic>.from(
        PiiRedactor.sanitizeValue(breadcrumb.data) as Map,
      );
    }
    return breadcrumb;
  }
}
