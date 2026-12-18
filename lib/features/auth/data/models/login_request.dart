import 'package:json_annotation/json_annotation.dart';

part 'login_request.g.dart';

@JsonSerializable()
class LoginRequest {
  new({required this.email, required this.password});

  factory fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);

  final String email;
  final String password;
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}
