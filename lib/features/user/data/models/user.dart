import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  const new({
    required this.id,
    required this.username,
    required this.email,
    required this.enabled,
    this.googleLinked = false,
    this.emailVerified = false,
    this.linkedProviders = const [],
  });

  factory fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  final int id;
  final String username;
  final String email;
  final bool enabled;
  @JsonKey(name: 'google_linked', defaultValue: false)
  final bool googleLinked;
  @JsonKey(name: 'email_verified', defaultValue: false)
  final bool emailVerified;
  @JsonKey(name: 'linked_providers', defaultValue: [])
  final List<String> linkedProviders;

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
