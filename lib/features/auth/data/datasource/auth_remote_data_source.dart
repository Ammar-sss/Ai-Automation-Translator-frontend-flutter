import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/features/auth/data/datasource/auth_api_service.dart';
import 'package:smart_translator_test/features/auth/data/models/password_reset_confirmation_request.dart';
import 'package:smart_translator_test/features/auth/data/models/password_reset_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_nonce_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_nonce_response.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/user/data/models/delete_my_account_request.dart';

import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/refresh_token_request.dart';
import '../models/register_request.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponse> login(LoginRequest loginRequest);
  Future<void> logout(RefreshTokenRequest request);
  Future<void> deleteMyAccount(DeleteMyAccountRequest request);
  Future<LoginResponse> refreshToken(RefreshTokenRequest request);
  Future<void> register(RegisterRequest registerRequest);
  Future<void> verifyCode(VerifyCodeRequest request);
  Future<void> resendCode(ResendCodeRequest request);
  Future<void> requestPasswordReset(PasswordResetRequest request);
  Future<void> resetPassword(PasswordResetConfirmationRequest request);
  Future<SocialNonceResponse> issueSocialNonce(String provider);
  Future<LoginResponse> socialLogin(SocialLoginRequest request);
  Future<LoginResponse> linkSocialIdentity(SocialLoginRequest request);
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl extends AuthRemoteDataSource {
  new({required this.apiService});

  final AuthApiService apiService;

  @override
  Future<LoginResponse> login(LoginRequest loginRequest) async {
    final apiResponse = await apiService.login(loginRequest);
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
    await apiService.logout(request);
  }

  @override
  Future<void> deleteMyAccount(DeleteMyAccountRequest request) async {
    await apiService.deleteMyAccount(request);
  }

  @override
  Future<LoginResponse> refreshToken(RefreshTokenRequest request) async {
    final apiResponse = await apiService.refreshToken(request);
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
    final apiResponse = await apiService.register(registerRequest);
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
    await apiService.verifyCode(request);
  }

  @override
  Future<void> resendCode(ResendCodeRequest request) async {
    await apiService.resendCode(request);
  }

  @override
  Future<void> requestPasswordReset(PasswordResetRequest request) async {
    await apiService.requestPasswordReset(request);
  }

  @override
  Future<void> resetPassword(PasswordResetConfirmationRequest request) async {
    await apiService.resetPassword(request);
  }

  @override
  Future<SocialNonceResponse> issueSocialNonce(String provider) async {
    final response = await apiService.issueSocialNonce(
      SocialNonceRequest(provider: provider),
    );
    if (response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'Could not start social sign-in.',
      );
    }
    return response.data!;
  }

  @override
  Future<LoginResponse> socialLogin(SocialLoginRequest request) async {
    final response = await apiService.socialLogin(request);
    if (response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'Social sign-in failed.',
      );
    }
    return response.data!;
  }

  @override
  Future<LoginResponse> linkSocialIdentity(SocialLoginRequest request) async {
    final response = await apiService.linkSocialIdentity(request);
    if (response.data == null) {
      throw AppException(
        response.message.isNotEmpty
            ? response.message
            : 'Could not link this social account.',
      );
    }
    return response.data!;
  }
}
