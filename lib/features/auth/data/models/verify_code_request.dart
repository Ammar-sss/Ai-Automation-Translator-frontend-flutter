import 'package:json_annotation/json_annotation.dart';

part 'verify_code_request.g.dart';

@JsonSerializable()
class VerifyCodeRequest {
  new({required this.email, required this.code, this.password = ''});

  factory fromJson(Map<String, dynamic> json) =>
      _$VerifyCodeRequestFromJson(json);

  final String email;
  final String code;
  final String password;
  Map<String, dynamic> toJson() => _$VerifyCodeRequestToJson(this);
}
