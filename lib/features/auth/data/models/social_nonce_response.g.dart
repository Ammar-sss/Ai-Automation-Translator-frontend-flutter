// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'social_nonce_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SocialNonceResponse _$SocialNonceResponseFromJson(Map<String, dynamic> json) =>
    SocialNonceResponse(
      nonce: json['nonce'] as String,
      expiresIn: (json['expiresIn'] as num).toInt(),
    );

Map<String, dynamic> _$SocialNonceResponseToJson(
  SocialNonceResponse instance,
) => <String, dynamic>{
  'nonce': instance.nonce,
  'expiresIn': instance.expiresIn,
};
