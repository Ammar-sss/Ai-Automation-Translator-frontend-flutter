import 'package:json_annotation/json_annotation.dart';

part 'resend_code_request.g.dart';

@JsonSerializable()
class ResendCodeRequest {
  new({required this.email});

  factory fromJson(Map<String, dynamic> json) =>
      _$ResendCodeRequestFromJson(json);

  final String email;
  Map<String, dynamic> toJson() => _$ResendCodeRequestToJson(this);
}
