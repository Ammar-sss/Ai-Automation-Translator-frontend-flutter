import 'package:json_annotation/json_annotation.dart';

part 'social_nonce_request.g.dart';

@JsonSerializable()
class SocialNonceRequest {
  const new({required this.provider});

  // The formatter does not accept the shorthand form suggested for this factory.
  // ignore: unnecessary_type_name_in_constructor
  factory SocialNonceRequest.fromJson(Map<String, dynamic> json) =>
      _$SocialNonceRequestFromJson(json);

  final String provider;

  Map<String, dynamic> toJson() => _$SocialNonceRequestToJson(this);
}
