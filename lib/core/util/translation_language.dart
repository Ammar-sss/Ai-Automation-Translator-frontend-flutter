import 'package:json_annotation/json_annotation.dart';

enum TranslationLanguage {
  @JsonValue('ARABIC')
  arabic('ARABIC'),

  @JsonValue('ENGLISH')
  english('ENGLISH'),

  @JsonValue('FRENCH')
  french('FRENCH'),

  @JsonValue('GERMAN')
  germany('GERMAN'),

  @JsonValue('ITALIAN')
  italy('ITALIAN'),

  @JsonValue('SPANISH')
  spanish('SPANISH'),

  @JsonValue('RUSSIAN')
  russian('RUSSIAN'),

  @JsonValue('KURDISH_SORANI')
  kurdishSorani('KURDISH_SORANI'),

  @JsonValue('KURDISH_KURMANJI')
  kurdishKurmanji('KURDISH_KURMANJI'),

  @JsonValue('KURDISH_BADINI')
  kurdishBadini('KURDISH_BADINI'),

  @JsonValue('DUTCH')
  dutch('DUTCH');

  new(this.backendValue);

  final String backendValue;

  /// Display label for UI (e.g. "German", "Italian", "Kurdish Sorani")
  String get displayName => switch (this) {
    TranslationLanguage.arabic => 'Arabic',
    TranslationLanguage.english => 'English',
    TranslationLanguage.french => 'French',
    TranslationLanguage.germany => 'German',
    TranslationLanguage.italy => 'Italian',
    TranslationLanguage.spanish => 'Spanish',
    TranslationLanguage.russian => 'Russian',
    TranslationLanguage.kurdishSorani => 'Kurdish Sorani',
    TranslationLanguage.kurdishKurmanji => 'Kurdish Kurmanji',
    TranslationLanguage.kurdishBadini => 'Kurdish Badini',
    TranslationLanguage.dutch => 'Dutch',
  };
}
