import 'package:json_annotation/json_annotation.dart';

part 'change_password_request.g.dart';

@JsonSerializable()
class ChangePasswordRequest {
  new({required this.currentPassword, required this.newPassword});

  factory fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestFromJson(json);

  final String currentPassword;
  final String newPassword;

  Map<String, dynamic> toJson() => _$ChangePasswordRequestToJson(this);
}
