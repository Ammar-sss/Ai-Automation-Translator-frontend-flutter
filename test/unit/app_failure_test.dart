import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';

void main() {
  test('captureAppResult returns a Right for successful work', () async {
    final result = await captureAppResult(() async => 42);

    expect(result, const Right<AppFailure, int>(42));
  });

  test('captureAppResult maps exceptions to an AppFailure', () async {
    final result = await captureAppResult<int>(() async {
      throw const AppException('Request rejected', statusCode: 422);
    });

    expect(
      result,
      const Left<AppFailure, int>(
        AppFailure('Request rejected', statusCode: 422),
      ),
    );
  });

  test('social token and nonce fields are redacted from logs', () {
    expect(
      PiiRedactor.sanitizeText(
        '{"idToken":"provider-id-token","nonce":"one-time-nonce"}',
      ),
      '{"idToken":"[REDACTED]","nonce":"[REDACTED]"}',
    );
    expect(
      PiiRedactor.sanitizeValue({
        'idToken': 'provider-id-token',
        'nonce': 'one-time-nonce',
      }),
      {'idToken': '[REDACTED]', 'nonce': '[REDACTED]'},
    );
  });

  test('preserves the backend account-link conflict code', () {
    final requestOptions = RequestOptions(path: '/api/v1/auth/social');
    final failure = AppFailure.fromError(
      DioException(
        requestOptions: requestOptions,
        response: Response<Map<String, dynamic>>(
          requestOptions: requestOptions,
          statusCode: 409,
          data: {
            'message':
                'Sign in to your existing account and link this provider.',
            'errorCode': 'ACCOUNT_LINK_REQUIRED',
          },
        ),
      ),
    );

    expect(failure.errorCode, 'ACCOUNT_LINK_REQUIRED');
  });
}
