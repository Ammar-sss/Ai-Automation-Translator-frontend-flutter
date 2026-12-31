import 'package:json_annotation/json_annotation.dart';

part 'social_login_request.g.dart';

@JsonSerializable()
class SocialLoginRequest {
  const new({
    required this.provider,
    required this.idToken,
    required this.nonce,
  });

  // The formatter does not accept the shorthand form suggested for this factory.
  // ignore: unnecessary_type_name_in_constructor
  factory SocialLoginRequest.fromJson(Map<String, dynamic> json) =>
      _$SocialLoginRequestFromJson(json);

  final String provider;
  final String idToken;
  final String nonce;

  Map<String, dynamic> toJson() => _$SocialLoginRequestToJson(this);
}
