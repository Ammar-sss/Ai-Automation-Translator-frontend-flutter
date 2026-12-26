import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';

class AuthSessionEntity {
  const new({
    required this.token,
    required this.refreshToken,
    required this.expiresIn,
    required this.refreshExpiresIn,
    required this.user,
    required this.roles,
  });

  final String token;
  final String refreshToken;
  final int expiresIn;
  final int refreshExpiresIn;
  final UserEntity? user;
  final List<String> roles;
}
