import 'package:json_annotation/json_annotation.dart';

part 'translate_request.g.dart';

@JsonSerializable()
class TranslateRequest {
  new({
    required this.termWord,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  factory fromJson(Map<String, dynamic> json) =>
      _$TranslateRequestFromJson(json);

  final String termWord;
  final String sourceLanguage;
  final String targetLanguage;
  Map<String, dynamic> toJson() => _$TranslateRequestToJson(this);
}
