import 'package:json_annotation/json_annotation.dart';

part 'ai_response.g.dart';

@JsonSerializable()
class AiResponse {
  new({
    required this.termWord,
    required this.exampleSentence,
    required this.termDefinitions,
    required this.exampleDefinition,
  });

  factory fromJson(Map<String, dynamic> json) =>
      _$AiResponseFromJson(json);

  final String termWord;
  final String exampleSentence;
  final Set<String> termDefinitions;
  final String exampleDefinition;
  Map<String, dynamic> toJson() => _$AiResponseToJson(this);
}
