import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  new({
    required this.id,
    required this.username,
    required this.email,
    required this.enabled,
  });

  factory fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  final int id;
  final String username;
  final String email;
  final bool enabled;
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
