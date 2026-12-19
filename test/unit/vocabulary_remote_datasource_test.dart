import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_remote_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

void main() {
  final term = Term(
    id: 21,
    termWord: 'hello',
    sourceLanguage: 'ENGLISH',
    targetLanguage: 'ARABIC',
    termDefinitions: {},
    termExamples: {},
    exampleDefinitions: {},
  );

  test('parses vocabulary page content from the backend response', () {
    final result = parseVocabularyTerms({
      'content': [term.toJson()],
      'totalElements': 1,
      'totalPages': 1,
    });

    expect(result, hasLength(1));
    expect(result.single.id, 21);
    expect(result.single.termWord, 'hello');
  });

  test('continues to parse a legacy list response', () {
    final result = parseVocabularyTerms([term.toJson()]);

    expect(result, hasLength(1));
    expect(result.single.termWord, 'hello');
  });
}
