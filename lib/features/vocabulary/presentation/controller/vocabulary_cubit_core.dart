part of 'vocabulary_cubit.dart';

mixin _VocabularyCubitCore on Cubit<VocabularyState> {
  VocabularyRepository get vocabularyRepository;

  /// In-memory cache of loaded terms for local list updates.
  List<TermEntity> _cachedTerms = [];
  List<TermEntity> _onlineTerms = [];
  bool _onlineStatusLoaded = false;
  bool _hasLoadedAllTerms = false;
  Future<void>? _allTermsRequest;
  Set<String> _cachedTermKeys = {};

  List<TermEntity> get cachedTerms => _cachedTerms;
  List<TermEntity> get syncedTerms => List.unmodifiable(_onlineTerms);
  bool get onlineStatusLoaded => _onlineStatusLoaded;

  TermEntity _termWithId(TermEntity term, int id) => TermEntity(
    id: id,
    termWord: term.termWord,
    sourceLanguage: term.sourceLanguage,
    targetLanguage: term.targetLanguage,
    definitions: term.definitions,
    examples: term.examples,
    exampleDefinitions: term.exampleDefinitions,
  );

  void _syncTermKeys() {
    _cachedTermKeys = _onlineTerms
        .where((term) => term.id > 0)
        .map(
          (term) => _buildTermKey(
            term.termWord,
            term.sourceLanguage,
            term.targetLanguage,
          ),
        )
        .toSet();
  }

  bool isTermSavedOnline(
    String word, {
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    return _cachedTermKeys.contains(
      _buildTermKey(word, sourceLanguage, targetLanguage),
    );
  }

  TermEntity? getSavedOnlineTerm(
    String word, {
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    final lower = word.trim().toLowerCase();
    final normalizedSource = _normalizeLangKey(sourceLanguage);
    final normalizedTarget = _normalizeLangKey(targetLanguage);

    for (final term in _onlineTerms) {
      if (term.id <= 0) continue;
      if (term.termWord.trim().toLowerCase() != lower) continue;
      if (normalizedSource.isNotEmpty &&
          _normalizeLangKey(term.sourceLanguage) != normalizedSource) {
        continue;
      }
      if (normalizedTarget.isNotEmpty &&
          _normalizeLangKey(term.targetLanguage) != normalizedTarget) {
        continue;
      }
      return term;
    }
    return null;
  }

  void _replaceOnlineTerm(TermEntity term) {
    final termKey = _buildTermKey(
      term.termWord,
      term.sourceLanguage,
      term.targetLanguage,
    );
    _onlineTerms = [
      term,
      ..._onlineTerms.where(
        (onlineTerm) =>
            onlineTerm.id != term.id &&
            _buildTermKey(
                  onlineTerm.termWord,
                  onlineTerm.sourceLanguage,
                  onlineTerm.targetLanguage,
                ) !=
                termKey,
      ),
    ];
    _onlineStatusLoaded = true;
    _syncTermKeys();
  }

  String? _firstNonBlank(Iterable<String> values) {
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  TermEntity _localTermForSave(TermEntity term) {
    final example = _firstNonBlank(term.examples);
    final exampleDefinition = _firstNonBlank(term.exampleDefinitions);
    return TermEntity(
      id: 0,
      termWord: term.termWord,
      sourceLanguage: term.sourceLanguage,
      targetLanguage: term.targetLanguage,
      definitions: term.definitions,
      examples: example == null ? {} : {example},
      exampleDefinitions: exampleDefinition == null ? {} : {exampleDefinition},
    );
  }
}

String _normalizeLangKey(String? lang) {
  return TranslationLanguage.tryParse(lang)?.backendValue ??
      lang?.trim().toLowerCase() ??
      '';
}

String _buildTermKey(
  String word,
  String? sourceLanguage,
  String? targetLanguage,
) {
  return '${word.trim().toLowerCase()}_${_normalizeLangKey(sourceLanguage)}_${_normalizeLangKey(targetLanguage)}';
}
