import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';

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
}
