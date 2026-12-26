import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';

/// Maps between data-layer [Term] DTOs and domain-layer [TermEntity] objects.
abstract final class TermMapper {
  static TermEntity toEntity(Term term) => TermEntity(
    id: term.id,
    termWord: term.termWord,
    sourceLanguage: term.sourceLanguage,
    targetLanguage: term.targetLanguage,
    definitions: term.termDefinitions.map((d) => d.definition).toSet(),
    examples: term.termExamples.map((e) => e.exampleSentence).toSet(),
    exampleDefinitions: term.exampleDefinitions
        .map((ed) => ed.exampleDefinition)
        .toSet(),
  );

  static Term toModel(TermEntity entity) => Term(
    id: entity.id,
    termWord: entity.termWord,
    sourceLanguage: entity.sourceLanguage,
    targetLanguage: entity.targetLanguage,
    termDefinitions: entity.definitions
        .map((d) => TermDefinition(id: 0, definition: d))
        .toSet(),
    termExamples: entity.examples
        .map((ex) => Example(id: 0, exampleSentence: ex))
        .toSet(),
    exampleDefinitions: entity.exampleDefinitions
        .map((ed) => ExampleDefinition(id: 0, exampleDefinition: ed))
        .toSet(),
  );
}
