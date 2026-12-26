import 'package:json_annotation/json_annotation.dart';

enum TranslationLanguage {
  @JsonValue('ARABIC')
  arabic('ARABIC'),

  @JsonValue('ENGLISH')
  english('ENGLISH'),

  @JsonValue('FRENCH')
  french('FRENCH'),

  @JsonValue('GERMAN')
  german('GERMAN'),

  @JsonValue('ITALIAN')
  italian('ITALIAN'),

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
    TranslationLanguage.german => 'German',
    TranslationLanguage.italian => 'Italian',
    TranslationLanguage.spanish => 'Spanish',
    TranslationLanguage.russian => 'Russian',
    TranslationLanguage.kurdishSorani => 'Kurdish Sorani',
    TranslationLanguage.kurdishKurmanji => 'Kurdish Kurmanji',
    TranslationLanguage.kurdishBadini => 'Kurdish Badini',
    TranslationLanguage.dutch => 'Dutch',
  };

  /// Compact uppercase code used in term language-pair badges (e.g. "AR", "EN", "KU").
  String get shortCode => switch (this) {
    TranslationLanguage.arabic => 'AR',
    TranslationLanguage.english => 'EN',
    TranslationLanguage.french => 'FR',
    TranslationLanguage.german => 'DE',
    TranslationLanguage.italian => 'IT',
    TranslationLanguage.spanish => 'ES',
    TranslationLanguage.russian => 'RU',
    TranslationLanguage.kurdishSorani => 'KU',
    TranslationLanguage.kurdishKurmanji => 'KU-K',
    TranslationLanguage.kurdishBadini => 'KU-B',
    TranslationLanguage.dutch => 'NL',
  };

  /// Language code used by text-to-speech services.
  String get ttsCode => switch (this) {
    TranslationLanguage.english => 'en',
    TranslationLanguage.arabic => 'ar',
    TranslationLanguage.french => 'fr',
    TranslationLanguage.german => 'de',
    TranslationLanguage.italian => 'it',
    TranslationLanguage.spanish => 'es',
    TranslationLanguage.russian => 'ru',
    TranslationLanguage.kurdishSorani => 'ckb',
    TranslationLanguage.kurdishKurmanji => 'kmr',
    TranslationLanguage.kurdishBadini => 'ku',
    TranslationLanguage.dutch => 'nl',
  };

  /// Parses either a backend enum name (e.g. "ARABIC") or short code (e.g. "ar").
  static TranslationLanguage? tryParse(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().toUpperCase();
    if (normalized.isEmpty) return null;

    for (final lang in TranslationLanguage.values) {
      if (lang.backendValue == normalized ||
          lang.name.toUpperCase() == normalized) {
        return lang;
      }
    }

    return switch (normalized) {
      'AR' => TranslationLanguage.arabic,
      'EN' => TranslationLanguage.english,
      'FR' => TranslationLanguage.french,
      'DE' || 'GERMAN' => TranslationLanguage.german,
      'IT' || 'ITALIAN' => TranslationLanguage.italian,
      'ES' => TranslationLanguage.spanish,
      'RU' => TranslationLanguage.russian,
      'CKB' || 'KURDISH' => TranslationLanguage.kurdishSorani,
      'KMR' => TranslationLanguage.kurdishKurmanji,
      'KU' => TranslationLanguage.kurdishBadini,
      'NL' => TranslationLanguage.dutch,
      _ => null,
    };
  }

  static String shortCodeFor(String? raw) {
    final parsed = tryParse(raw);
    if (parsed != null) return parsed.shortCode;
    final trimmed = raw?.trim().toUpperCase() ?? '';
    if (trimmed.isEmpty) return '?';
    return trimmed.length <= 3 ? trimmed : trimmed.substring(0, 2);
  }
}
