import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';

@immutable
class AppFailure {
  const new(this.message, {this.statusCode});

  factory fromError(
    Object error, {
    String fallback = 'An unexpected error occurred. Please try again.',
  }) {
    final exception = ApiErrorHandler.handle(error, fallback: fallback);
    return AppFailure(exception.message, statusCode: exception.statusCode);
  }

  final String message;
  final int? statusCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppFailure &&
          other.message == message &&
          other.statusCode == statusCode;

  @override
  int get hashCode => Object.hash(message, statusCode);
}

Future<Either<AppFailure, T>> captureAppResult<T>(
  Future<T> Function() action, {
  String fallback = 'An unexpected error occurred. Please try again.',
}) async {
  try {
    return Right(await action());
  } on Object catch (error) {
    return Left(AppFailure.fromError(error, fallback: fallback));
  }
}
