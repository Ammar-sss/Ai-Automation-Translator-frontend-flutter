import 'package:fpdart/fpdart.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';

import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<AppFailure, UserEntity>> getProfile({
    bool forceRefresh = false,
  });
  Future<Either<AppFailure, UserEntity>> updateProfile({
    required String username,
    String? email,
  });
  Future<Either<AppFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<Either<AppFailure, Unit>> deleteAccount({required String password});
}
