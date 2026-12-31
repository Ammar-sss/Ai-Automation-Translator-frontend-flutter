class UserEntity {
  const new({
    required this.id,
    required this.username,
    required this.email,
    required this.enabled,
    this.googleLinked = false,
    this.emailVerified = false,
    this.linkedProviders = const [],
  });

  final int id;
  final String username;
  final String email;
  final bool enabled;
  final bool googleLinked;
  final bool emailVerified;
  final List<String> linkedProviders;
}
