import 'package:json_annotation/json_annotation.dart';

part 'delete_my_account_request.g.dart';

@JsonSerializable()
class DeleteMyAccountRequest {
  new({required this.password});

  factory fromJson(Map<String, dynamic> json) =>
      _$DeleteMyAccountRequestFromJson(json);

  final String password;

  Map<String, dynamic> toJson() => _$DeleteMyAccountRequestToJson(this);
}
