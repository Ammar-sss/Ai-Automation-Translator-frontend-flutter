import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_api_service.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';

import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/refresh_token_request.dart';
import '../models/register_request.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponse> login(LoginRequest loginRequest);
  Future<void> logout(RefreshTokenRequest request);
  Future<void> deleteMyAccount();
  Future<LoginResponse> refreshToken(RefreshTokenRequest request);
  Future<void> register(RegisterRequest registerRequest);
  Future<void> verifyCode(VerifyCodeRequest request);
  Future<void> resendCode(ResendCodeRequest request);
}

class AuthRemoteDataSourceImpl extends AuthRemoteDataSource {
  new({required this._apiService});

  final AuthApiService _apiService;

  @override
  Future<LoginResponse> login(LoginRequest loginRequest) async {
    final apiResponse = await _apiService.login(loginRequest);
    if (apiResponse.data == null) {
      throw AppException(
        apiResponse.message.isNotEmpty
            ? apiResponse.message
            : 'Login failed: no data returned',
      );
    }
    return apiResponse.data!;
  }

  @override
  Future<void> logout(RefreshTokenRequest request) async {
    await _apiService.logout(request);
  }

  @override
  Future<void> deleteMyAccount() async {
    await _apiService.deleteMyAccount();
  }

  @override
  Future<LoginResponse> refreshToken(RefreshTokenRequest request) async {
    final apiResponse = await _apiService.refreshToken(request);
    if (apiResponse.data == null) {
      throw AppException(
        apiResponse.message.isNotEmpty
            ? apiResponse.message
            : 'Token refresh failed: no data returned',
      );
    }
    return apiResponse.data!;
  }

  @override
  Future<void> register(RegisterRequest registerRequest) async {
    final apiResponse = await _apiService.register(registerRequest);
    if (apiResponse.statusCode != 200 &&
        apiResponse.statusCode != 201 &&
        apiResponse.statusCode != 202) {
      throw AppException(
        apiResponse.message.isNotEmpty
            ? apiResponse.message
            : 'Registration failed',
      );
    }
  }

  @override
  Future<void> verifyCode(VerifyCodeRequest request) async {
    await _apiService.verifyCode(request);
  }

  @override
  Future<void> resendCode(ResendCodeRequest request) async {
    await _apiService.resendCode(request);
  }
}
