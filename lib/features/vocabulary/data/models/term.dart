import 'package:json_annotation/json_annotation.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

part 'term.g.dart';

@JsonSerializable()
class Term {
  new({
    required this.id,
    required this.termWord,
    required this.termDefinitions,
    required this.termExamples,
    required this.exampleDefinitions,
    this.sourceLanguage,
    this.targetLanguage,
  });

  factory fromJson(Map<String, dynamic> json) => _$TermFromJson(json);

  final int id;
  final String termWord;
  final String? sourceLanguage;
  final String? targetLanguage;
  final Set<TermDefinition> termDefinitions;
  final Set<Example> termExamples;
  final Set<ExampleDefinition> exampleDefinitions;
  Map<String, dynamic> toJson() => _$TermToJson(this);
}
