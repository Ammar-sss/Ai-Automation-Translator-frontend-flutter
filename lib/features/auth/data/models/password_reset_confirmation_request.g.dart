// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_reset_confirmation_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PasswordResetConfirmationRequest _$PasswordResetConfirmationRequestFromJson(
  Map<String, dynamic> json,
) => PasswordResetConfirmationRequest(
  email: json['email'] as String,
  code: json['code'] as String,
  newPassword: json['newPassword'] as String,
);

Map<String, dynamic> _$PasswordResetConfirmationRequestToJson(
  PasswordResetConfirmationRequest instance,
) => <String, dynamic>{
  'email': instance.email,
  'code': instance.code,
  'newPassword': instance.newPassword,
};
