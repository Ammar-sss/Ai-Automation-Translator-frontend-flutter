import 'package:json_annotation/json_annotation.dart';

part 'password_reset_request.g.dart';

@JsonSerializable()
class PasswordResetRequest {
  new({required this.email});

  factory fromJson(Map<String, dynamic> json) =>
      _$PasswordResetRequestFromJson(json);

  final String email;

  Map<String, dynamic> toJson() => _$PasswordResetRequestToJson(this);
}
