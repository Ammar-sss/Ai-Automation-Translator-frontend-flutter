import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';
import 'package:smart_translator_test/core/network/api_endpoint.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/features/auth/data/models/login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/login_response.dart';
import 'package:smart_translator_test/features/auth/data/models/password_reset_confirmation_request.dart';
import 'package:smart_translator_test/features/auth/data/models/password_reset_request.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/models/register_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_nonce_request.dart';
import 'package:smart_translator_test/features/auth/data/models/social_nonce_response.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/user/data/models/delete_my_account_request.dart';

part 'auth_api_service.g.dart';

@RestApi()
abstract class AuthApiService {
  factory(Dio dio, {String baseUrl}) = _AuthApiService;

  @POST(ApiEndpoint.login)
  Future<ApiResponse<LoginResponse>> login(@Body() LoginRequest loginRequest);

  @POST(ApiEndpoint.register)
  Future<ApiResponse<dynamic>> register(
    @Body() RegisterRequest registerRequest,
  );

  @POST(ApiEndpoint.verifyCode)
  Future<ApiResponse<void>> verifyCode(@Body() VerifyCodeRequest request);

  @POST(ApiEndpoint.resendCode)
  Future<ApiResponse<void>> resendCode(@Body() ResendCodeRequest request);

  @POST(ApiEndpoint.forgotPassword)
  Future<ApiResponse<void>> requestPasswordReset(
    @Body() PasswordResetRequest request,
  );

  @POST(ApiEndpoint.resetPassword)
  Future<ApiResponse<void>> resetPassword(
    @Body() PasswordResetConfirmationRequest request,
  );

  @POST(ApiEndpoint.refresh)
  Future<ApiResponse<LoginResponse>> refreshToken(
    @Body() RefreshTokenRequest request,
  );

  @POST(ApiEndpoint.logout)
  Future<ApiResponse<void>> logout(@Body() RefreshTokenRequest request);

  @POST(ApiEndpoint.socialNonce)
  Future<ApiResponse<SocialNonceResponse>> issueSocialNonce(
    @Body() SocialNonceRequest request,
  );

  @POST(ApiEndpoint.socialLogin)
  Future<ApiResponse<LoginResponse>> socialLogin(
    @Body() SocialLoginRequest request,
  );

  @POST(ApiEndpoint.socialLink)
  Future<ApiResponse<LoginResponse>> linkSocialIdentity(
    @Body() SocialLoginRequest request,
  );

  @DELETE(ApiEndpoint.profile)
  Future<ApiResponse<void>> deleteMyAccount(
    @Body() DeleteMyAccountRequest request,
  );
}
