import '../../data/models/login_request.dart';
import '../../data/models/login_response.dart';
import '../../data/models/refresh_token_request.dart';
import '../../data/models/register_request.dart';
import '../../data/models/resend_code_request.dart';
import '../../data/models/verify_code_request.dart';

abstract class AuthRepository {
  Future<LoginResponse> login(LoginRequest loginRequest);
  Future<void> register(RegisterRequest registerRequest);
  Future<void> verifyCode(VerifyCodeRequest request);
  Future<void> resendCode(ResendCodeRequest request);
  Future<LoginResponse> refreshToken(RefreshTokenRequest request);
  Future<void> logout(RefreshTokenRequest request);
  Future<void> deleteMyAccount();
  Future<void> clearLocalData();
}
