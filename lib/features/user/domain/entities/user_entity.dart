class UserEntity {
  const new({
    required this.id,
    required this.username,
    required this.email,
    required this.enabled,
  });

  final int id;
  final String username;
  final String email;
  final bool enabled;
}
