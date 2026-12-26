import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';

void main() {
  test('provides a text-to-speech code for every translation language', () {
    expect(
      TranslationLanguage.values.map((language) => language.ttsCode).toList(),
      ['ar', 'en', 'fr', 'de', 'it', 'es', 'ru', 'ckb', 'kmr', 'ku', 'nl'],
    );
  });
}
