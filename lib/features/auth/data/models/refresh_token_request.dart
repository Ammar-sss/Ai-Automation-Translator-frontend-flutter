import 'package:json_annotation/json_annotation.dart';

part 'refresh_token_request.g.dart';

@JsonSerializable()
class RefreshTokenRequest {
  new({required this.refreshToken});

  factory fromJson(Map<String, dynamic> json) =>
      _$RefreshTokenRequestFromJson(json);

  final String refreshToken;
  Map<String, dynamic> toJson() => _$RefreshTokenRequestToJson(this);
}
