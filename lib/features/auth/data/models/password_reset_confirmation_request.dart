import 'package:json_annotation/json_annotation.dart';

part 'password_reset_confirmation_request.g.dart';

@JsonSerializable()
class PasswordResetConfirmationRequest {
  new({required this.email, required this.code, required this.newPassword});

  factory fromJson(Map<String, dynamic> json) =>
      _$PasswordResetConfirmationRequestFromJson(json);

  final String email;
  final String code;
  final String newPassword;

  Map<String, dynamic> toJson() =>
      _$PasswordResetConfirmationRequestToJson(this);
}
