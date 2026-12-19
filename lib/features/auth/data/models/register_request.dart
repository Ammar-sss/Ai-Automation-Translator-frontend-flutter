import 'package:json_annotation/json_annotation.dart';

part 'register_request.g.dart';

@JsonSerializable()
class RegisterRequest {
  new({required this.username, required this.email, required this.password});

  factory fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestFromJson(json);

  final String username;
  final String email;
  final String password;
  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}
