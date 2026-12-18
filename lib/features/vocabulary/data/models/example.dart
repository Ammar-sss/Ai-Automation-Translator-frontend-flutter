import 'package:json_annotation/json_annotation.dart';

part 'example.g.dart';

@JsonSerializable()
class Example {
  new({required this.id, required this.exampleSentence});

  factory fromJson(Map<String, dynamic> json) =>
      _$ExampleFromJson(json);

  final int id;
  final String exampleSentence;
  Map<String, dynamic> toJson() => _$ExampleToJson(this);
}
