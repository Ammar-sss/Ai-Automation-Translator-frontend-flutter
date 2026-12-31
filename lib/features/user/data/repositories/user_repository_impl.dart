import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/user/data/datasource/user_remote_data_source.dart';
import 'package:smart_translator_test/features/user/data/models/change_password_request.dart';
import 'package:smart_translator_test/features/user/data/models/delete_my_account_request.dart';
import 'package:smart_translator_test/features/user/data/models/update_user_profile_request.dart';
import 'package:smart_translator_test/features/user/data/models/user.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';

@LazySingleton(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  new({required this.userRemoteDataSource, required this.secureStorageService});

  final UserRemoteDataSource userRemoteDataSource;
  final SecureStorageService secureStorageService;

  UserEntity _mapUserToEntity(User u) => UserEntity(
    id: u.id,
    username: u.username,
    email: u.email,
    enabled: u.enabled,
    googleLinked: u.googleLinked,
    emailVerified: u.emailVerified,
    linkedProviders: u.linkedProviders,
  );

  @override
  Future<Either<AppFailure, UserEntity>> getProfile({
    bool forceRefresh = false,
  }) async {
    try {
      if (!forceRefresh) {
        final cachedUser = await _getCachedProfile();
        if (cachedUser != null) return Right(cachedUser);
      }

      final response = await userRemoteDataSource.getProfile();
      if (response.data != null) {
        await secureStorageService.saveUserJson(
          jsonEncode(response.data!.toJson()),
        );
        return Right(_mapUserToEntity(response.data!));
      }
      throw AppException(response.message, statusCode: response.statusCode);
    } on Object catch (error) {
      try {
        final cachedUser = await _getCachedProfile();
        if (cachedUser != null) return Right(cachedUser);
      } on Object {
        // Keep the original API/storage failure as the useful result.
      }
      return Left(
        AppFailure.fromError(
          error,
          fallback: 'Failed to load profile. Please try again.',
        ),
      );
    }
  }

  Future<UserEntity?> _getCachedProfile() async {
    final cachedJson = await secureStorageService.getUserJson();
    if (cachedJson == null) return null;
    final userMap = jsonDecode(cachedJson) as Map<String, dynamic>;
    return _mapUserToEntity(User.fromJson(userMap));
  }

  @override
  Future<Either<AppFailure, UserEntity>> updateProfile({
    required String username,
    String? email,
  }) => captureAppResult(() async {
    final response = await userRemoteDataSource.updateProfile(
      UpdateUserProfile(username: username),
    );
    if (response.data != null) {
      // Update local cache on successful profile update
      await secureStorageService.saveUserJson(
        jsonEncode(response.data!.toJson()),
      );
      return _mapUserToEntity(response.data!);
    }
    throw AppException(response.message, statusCode: response.statusCode);
  }, fallback: 'Failed to update profile. Please try again.');

  @override
  Future<Either<AppFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => captureAppResult(() async {
    await userRemoteDataSource.changePassword(
      ChangePasswordRequest(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
    return unit;
  }, fallback: 'Failed to change password. Please try again.');

  @override
  Future<Either<AppFailure, Unit>> deleteAccount({required String password}) =>
      captureAppResult(() async {
        await userRemoteDataSource.deleteAccount(
          DeleteMyAccountRequest(password: password),
        );
        await secureStorageService.clearToken();
        await secureStorageService.clearUser();
        await secureStorageService.clearLastUserId();
        return unit;
      }, fallback: 'Failed to delete account. Please try again.');
}
