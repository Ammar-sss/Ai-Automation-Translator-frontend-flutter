import 'package:fpdart/fpdart.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';

Either<AppFailure, T> right<T>(T value) => Right<AppFailure, T>(value);

Either<AppFailure, T> left<T>(String message, {int? statusCode}) =>
    Left<AppFailure, T>(AppFailure(message, statusCode: statusCode));

Either<AppFailure, Unit> rightUnit() => const Right<AppFailure, Unit>(unit);
