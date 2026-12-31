// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  id: (json['id'] as num).toInt(),
  username: json['username'] as String,
  email: json['email'] as String,
  enabled: json['enabled'] as bool,
  googleLinked: json['google_linked'] as bool? ?? false,
  emailVerified: json['email_verified'] as bool? ?? false,
  linkedProviders:
      (json['linked_providers'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'email': instance.email,
  'enabled': instance.enabled,
  'google_linked': instance.googleLinked,
  'email_verified': instance.emailVerified,
  'linked_providers': instance.linkedProviders,
};
