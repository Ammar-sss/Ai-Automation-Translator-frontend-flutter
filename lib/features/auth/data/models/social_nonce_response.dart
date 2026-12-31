import 'package:json_annotation/json_annotation.dart';

part 'social_nonce_response.g.dart';

@JsonSerializable()
class SocialNonceResponse {
  const new({required this.nonce, required this.expiresIn});

  // The formatter does not accept the shorthand form suggested for this factory.
  // ignore: unnecessary_type_name_in_constructor
  factory SocialNonceResponse.fromJson(Map<String, dynamic> json) =>
      _$SocialNonceResponseFromJson(json);

  final String nonce;
  final int expiresIn;

  Map<String, dynamic> toJson() => _$SocialNonceResponseToJson(this);
}
