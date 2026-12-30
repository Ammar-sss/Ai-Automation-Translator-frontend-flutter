class ApiEndpoint {
  static const String _v1 = '/api/v1';
  static const String health = '/actuator/health';

  static const String login = '$_v1/auth/login';
  static const String register = '$_v1/auth/register';
  static const String verifyCode = '$_v1/auth/verify-email';
  static const String resendCode = '$_v1/auth/resend-verification';
  static const String forgotPassword = '$_v1/auth/password/forgot';
  static const String resetPassword = '$_v1/auth/password/reset';
  static const String logout = '$_v1/auth/logout';
  static const String refresh = '$_v1/auth/refresh';
  static const String socialNonce = '$_v1/auth/social/nonce';
  static const String socialLogin = '$_v1/auth/social';
  static const String socialLink = '$_v1/auth/social/link';

  static const String profile = '$_v1/users/me';
  static const String changePassword = '$_v1/users/me/password';

  static const String translate = '$_v1/translate';
  static const String tts = '$_v1/tts/synthesize';

  static const String confirmTermSave = '$_v1/vocabulary';
  static const String findTermByKey = '$_v1/vocabulary/match';
  static const String getTermById = '$_v1/vocabulary/{id}';
  static const String getAllTerms = '$_v1/vocabulary';
  static const String updateTermById = '$_v1/vocabulary/{id}';
  static const String deleteTermById = '$_v1/vocabulary/{id}';
}
