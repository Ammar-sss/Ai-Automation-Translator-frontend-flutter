import 'package:smart_translator_test/core/util/api_response.dart';

import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<ApiResponse<UserEntity>> getProfile({bool forceRefresh = false});
  Future<ApiResponse<UserEntity>> updateProfile({
    required String username,
    String? email,
  });
  Future<ApiResponse<void>> deleteAccount();
}
