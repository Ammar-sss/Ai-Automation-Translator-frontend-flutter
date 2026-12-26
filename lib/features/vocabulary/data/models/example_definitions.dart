import 'package:json_annotation/json_annotation.dart';

part 'example_definitions.g.dart';

Object? _readExampleTranslation(Map<dynamic, dynamic> json, String key) {
  return json['exampleTranslation'] ?? json['exampleDefinition'] ?? '';
}

@JsonSerializable()
class ExampleDefinition {
  new({required this.id, required this.exampleDefinition});

  factory fromJson(Map<String, dynamic> json) =>
      _$ExampleDefinitionFromJson(json);

  final int id;

  @JsonKey(readValue: _readExampleTranslation)
  final String exampleDefinition;
  Map<String, dynamic> toJson() => _$ExampleDefinitionToJson(this);
}
