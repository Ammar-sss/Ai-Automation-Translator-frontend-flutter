import 'package:json_annotation/json_annotation.dart';

part 'update_user_profile_request.g.dart';

@JsonSerializable()
class UpdateUserProfile {
  new({required this.username});

  factory fromJson(Map<String, dynamic> json) =>
      _$UpdateUserProfileFromJson(json);

  final String username;
  Map<String, dynamic> toJson() => _$UpdateUserProfileToJson(this);
}
