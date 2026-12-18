import 'package:json_annotation/json_annotation.dart';

part 'verify_code_request.g.dart';

@JsonSerializable()
class VerifyCodeRequest {
  new({required this.email, required this.code});

  factory fromJson(Map<String, dynamic> json) =>
      _$VerifyCodeRequestFromJson(json);

  final String email;
  final String code;
  Map<String, dynamic> toJson() => _$VerifyCodeRequestToJson(this);
}
