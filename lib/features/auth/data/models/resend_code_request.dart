import 'package:json_annotation/json_annotation.dart';

part 'resend_code_request.g.dart';

@JsonSerializable()
class ResendCodeRequest {
  final String email;

  new({required this.email});

  factory ResendCodeRequest.fromJson(Map<String, dynamic> json) =>
      _$ResendCodeRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ResendCodeRequestToJson(this);
}
