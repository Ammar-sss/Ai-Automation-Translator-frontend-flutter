import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

part 'vocabulary_state.dart';

class VocabularyCubit extends Cubit<VocabularyState> {
  new(this.vocabularyRepository) : super(const VocabularyInitial());

  final VocabularyRepository vocabularyRepository;

  /// In-memory cache of loaded terms for local list updates.
  List<Term> _cachedTerms = [];
  List<Term> _onlineTerms = [];
  bool _onlineStatusLoaded = false;
  bool _hasLoadedAllTerms = false;
  Future<void>? _allTermsRequest;

  List<Term> get cachedTerms => _cachedTerms;
  List<Term> get syncedTerms => List.unmodifiable(_onlineTerms);
  bool get onlineStatusLoaded => _onlineStatusLoaded;

  TermEntity _mapTermToEntity(Term t) => TermEntity(
    id: t.id,
    termWord: t.termWord,
    sourceLanguage: t.sourceLanguage,
    targetLanguage: t.targetLanguage,
    definitions: t.termDefinitions.map((d) => d.definition).toSet(),
    examples: t.termExamples.map((e) => e.exampleSentence).toSet(),
    exampleDefinitions: t.exampleDefinitions
        .map((ed) => ed.exampleDefinition)
        .toSet(),
  );

  Term _mapEntityToTerm(TermEntity e) => Term(
    id: e.id,
    termWord: e.termWord,
    sourceLanguage: e.sourceLanguage,
    targetLanguage: e.targetLanguage,
    termDefinitions: e.definitions
        .map((d) => TermDefinition(id: 0, definition: d))
        .toSet(),
    termExamples: e.examples
        .map((ex) => Example(id: 0, exampleSentence: ex))
        .toSet(),
    exampleDefinitions: e.exampleDefinitions
        .map((ed) => ExampleDefinition(id: 0, exampleDefinition: ed))
        .toSet(),
  );

  Term _termWithId(Term term, int id) => Term(
    id: id,
    termWord: term.termWord,
    sourceLanguage: term.sourceLanguage,
    targetLanguage: term.targetLanguage,
    termDefinitions: term.termDefinitions,
    termExamples: term.termExamples,
    exampleDefinitions: term.exampleDefinitions,
  );

  Set<String> _cachedTermKeys = {};

  static String _normalizeLangKey(String? lang) {
    if (lang == null || lang.trim().isEmpty) return '';
    final lower = lang.trim().toLowerCase();
    return switch (lower) {
      'en' || 'english' => 'english',
      'ar' || 'arabic' => 'arabic',
      'es' || 'spanish' => 'spanish',
      'fr' || 'french' => 'french',
      'de' || 'german' => 'german',
      'it' || 'italian' => 'italian',
      'ru' || 'russian' => 'russian',
      'nl' || 'dutch' => 'dutch',
      _ => lower,
    };
  }

  static String _buildTermKey(String word, String? src, String? tgt) {
    return '${word.trim().toLowerCase()}_${_normalizeLangKey(src)}_${_normalizeLangKey(tgt)}';
  }

  void _syncTermKeys() {
    _cachedTermKeys = _onlineTerms
        .where((term) => term.id > 0)
        .map(
          (t) => _buildTermKey(t.termWord, t.sourceLanguage, t.targetLanguage),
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

  Term? getSavedOnlineTerm(
    String word, {
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    final lower = word.trim().toLowerCase();
    final normSrc = _normalizeLangKey(sourceLanguage);
    final normTgt = _normalizeLangKey(targetLanguage);

    for (final term in _onlineTerms) {
      if (term.id <= 0) continue;
      if (term.termWord.trim().toLowerCase() != lower) continue;
      if (normSrc.isNotEmpty) {
        if (_normalizeLangKey(term.sourceLanguage) != normSrc) continue;
      }
      if (normTgt.isNotEmpty) {
        if (_normalizeLangKey(term.targetLanguage) != normTgt) continue;
      }
      return term;
    }
    return null;
  }

  Future<Term?> findSyncedTerm({
    required String termWord,
    required String sourceLanguage,
    required String targetLanguage,
    bool forceRefresh = false,
  }) async {
    final cachedTerm = getSavedOnlineTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    if (cachedTerm != null && !forceRefresh) return cachedTerm;

    final entity = await vocabularyRepository.findSyncedTerm(
      termWord: termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    if (entity == null) {
      if (forceRefresh && cachedTerm != null) {
        final key = _buildTermKey(termWord, sourceLanguage, targetLanguage);
        _onlineTerms = _onlineTerms
            .where(
              (term) =>
                  _buildTermKey(
                    term.termWord,
                    term.sourceLanguage,
                    term.targetLanguage,
                  ) !=
                  key,
            )
            .toList();
        _onlineStatusLoaded = true;
        _syncTermKeys();
        emit(VocabularyLoaded(terms: _cachedTerms));
      }
      return null;
    }

    final term = _mapEntityToTerm(entity);
    _replaceOnlineTerm(term);
    emit(VocabularyLoaded(terms: _cachedTerms));
    return term;
  }

  void _replaceOnlineTerm(Term term) {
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

  Term _mapSaveRequestToTerm(SaveTermRequest req) {
    return Term(
      id: 0,
      termWord: req.termWord,
      sourceLanguage: req.sourceLanguage.backendValue,
      targetLanguage: req.targetLanguage.backendValue,
      termDefinitions: req.termDefinitions
          .map((d) => TermDefinition(id: 0, definition: d))
          .toSet(),
      termExamples: req.exampleSentence?.trim().isNotEmpty == true
          ? {Example(id: 0, exampleSentence: req.exampleSentence!.trim())}
          : {},
      exampleDefinitions: req.exampleDefinition?.trim().isNotEmpty == true
          ? {
              ExampleDefinition(
                id: 0,
                exampleDefinition: req.exampleDefinition!.trim(),
              ),
            }
          : {},
    );
  }

  Future<Term?> confirmTermSave(SaveTermRequest saveTermRequest) async {
    emit(VocabularyLoaded(terms: _cachedTerms, isSaving: true));
    try {
      final response = await vocabularyRepository.confirmTermSave(
        termWord: saveTermRequest.termWord,
        sourceLanguage: saveTermRequest.sourceLanguage.backendValue,
        targetLanguage: saveTermRequest.targetLanguage.backendValue,
        definitions: saveTermRequest.termDefinitions.toSet(),
        exampleSentence: saveTermRequest.exampleSentence ?? '',
        exampleDefinition: saveTermRequest.exampleDefinition ?? '',
      );

      if (response.statusCode == 409) {
        throw AppException(response.message, statusCode: response.statusCode);
      }

      if (response.data != null ||
          response.statusCode == 200 ||
          response.statusCode == 201) {
        final serverTermEntity = response.data;
        final termWithLangs = serverTermEntity != null
            ? _mapEntityToTerm(serverTermEntity)
            : _mapSaveRequestToTerm(saveTermRequest);

        final termKey = _buildTermKey(
          termWithLangs.termWord,
          termWithLangs.sourceLanguage,
          termWithLangs.targetLanguage,
        );
        if (termWithLangs.id > 0) {
          _onlineTerms = [
            termWithLangs,
            ..._onlineTerms.where(
              (term) =>
                  term.id != termWithLangs.id &&
                  _buildTermKey(
                        term.termWord,
                        term.sourceLanguage,
                        term.targetLanguage,
                      ) !=
                      termKey,
            ),
          ];
          _onlineStatusLoaded = true;
        }

        // Replace only the matching word/language pair in the local cache.
        _cachedTerms = [
          termWithLangs,
          ..._cachedTerms.where(
            (term) =>
                _buildTermKey(
                  term.termWord,
                  term.sourceLanguage,
                  term.targetLanguage,
                ) !=
                termKey,
          ),
        ];
        _syncTermKeys();
        try {
          await vocabularyRepository.updateLocalTerm(
            _mapTermToEntity(termWithLangs),
          );
        } catch (_) {}

        emit(VocabularyLoaded(terms: _cachedTerms, savedTerm: termWithLangs));
        return termWithLangs;
      } else {
        final errorMsg = response.message.isNotEmpty
            ? response.message
            : 'Failed to sync term online';
        throw AppException(errorMsg, statusCode: response.statusCode);
      }
    } catch (e) {
      final appEx = e is AppException ? e : ApiErrorHandler.handle(e);
      if (appEx.statusCode == 409) {
        final duplicate = await findSyncedTerm(
          termWord: saveTermRequest.termWord,
          sourceLanguage: saveTermRequest.sourceLanguage.backendValue,
          targetLanguage: saveTermRequest.targetLanguage.backendValue,
          forceRefresh: true,
        );
        if (duplicate != null) return null;
      }
      emit(VocabularyLoaded(terms: _cachedTerms, message: appEx.message));
      rethrow;
    }
  }

  Future<Term> updateSyncedTerm({
    required int id,
    required SaveTermRequest saveTermRequest,
    int? folderId,
  }) async {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'Must be a positive online term ID.');
    }
    emit(VocabularyLoaded(terms: _cachedTerms, isSaving: true));
    try {
      final response = await vocabularyRepository.updateSyncedTerm(
        id: id,
        termWord: saveTermRequest.termWord,
        sourceLanguage: saveTermRequest.sourceLanguage.backendValue,
        targetLanguage: saveTermRequest.targetLanguage.backendValue,
        definitions: saveTermRequest.termDefinitions,
        exampleSentence: saveTermRequest.exampleSentence ?? '',
        exampleDefinition: saveTermRequest.exampleDefinition ?? '',
      );
      if (response.data == null) {
        throw AppException(
          response.message.isNotEmpty
              ? response.message
              : 'Failed to update the synced term.',
          statusCode: response.statusCode,
        );
      }

      final updatedTerm = _mapEntityToTerm(response.data!);
      final termKey = _buildTermKey(
        updatedTerm.termWord,
        updatedTerm.sourceLanguage,
        updatedTerm.targetLanguage,
      );
      _replaceOnlineTerm(updatedTerm);
      _cachedTerms = [
        updatedTerm,
        ..._cachedTerms.where(
          (term) =>
              _buildTermKey(
                term.termWord,
                term.sourceLanguage,
                term.targetLanguage,
              ) !=
              termKey,
        ),
      ];
      try {
        await vocabularyRepository.updateLocalTerm(
          _mapTermToEntity(updatedTerm),
        );
        if (folderId != null) {
          await vocabularyRepository.updateLocalTermInFolder(
            _mapTermToEntity(updatedTerm),
            folderId: folderId,
          );
        }
      } catch (_) {}

      emit(VocabularyLoaded(terms: _cachedTerms, savedTerm: updatedTerm));
      return updatedTerm;
    } catch (e) {
      final appEx = e is AppException ? e : ApiErrorHandler.handle(e);
      emit(VocabularyLoaded(terms: _cachedTerms, message: appEx.message));
      rethrow;
    }
  }

  Future<void> getTermById(int id) async {
    emit(VocabularyLoaded(terms: _cachedTerms, isLoading: true));
    try {
      final response = await vocabularyRepository.getTermById(id);
      if (response.data != null) {
        emit(
          TermDetailLoaded(
            terms: _cachedTerms,
            term: _mapEntityToTerm(response.data!),
          ),
        );
      } else {
        emit(VocabularyLoaded(terms: _cachedTerms, message: response.message));
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(VocabularyLoaded(terms: _cachedTerms, message: error));
    }
  }

  Future<void> getAllTerms({bool force = false}) {
    final activeRequest = _allTermsRequest;
    if (activeRequest != null) return activeRequest;
    if (!force && _hasLoadedAllTerms) return Future<void>.value();

    final request = _fetchAllTerms();
    _allTermsRequest = request;
    return request.whenComplete(() {
      if (identical(_allTermsRequest, request)) _allTermsRequest = null;
    });
  }

  Future<void> _fetchAllTerms() async {
    var localTerms = <Term>[];
    try {
      final localEntities = await vocabularyRepository.getLocalTerms();
      if (localEntities.isNotEmpty) {
        localTerms = localEntities.map(_mapEntityToTerm).toList();
      }
    } catch (_) {}

    _cachedTerms = localTerms;
    _syncTermKeys();
    emit(VocabularyLoaded(terms: _cachedTerms, isLoading: true));

    try {
      final response = await vocabularyRepository.getAllTerms();
      if (response.data != null) {
        _hasLoadedAllTerms = true;
        final serverTerms = response.data!.map(_mapEntityToTerm).toList();
        _onlineTerms = serverTerms.where((term) => term.id > 0).toList();
        _onlineStatusLoaded = true;
        _syncTermKeys();
        final onlineKeys = _onlineTerms
            .map(
              (term) => _buildTermKey(
                term.termWord,
                term.sourceLanguage,
                term.targetLanguage,
              ),
            )
            .toSet();
        final localTermsWithCloudStatus = <Term>[];
        for (final term in localTerms) {
          final key = _buildTermKey(
            term.termWord,
            term.sourceLanguage,
            term.targetLanguage,
          );
          if (term.id > 0 && !onlineKeys.contains(key)) {
            try {
              await vocabularyRepository.resetLocalTermCloudStatus(term.id);
            } catch (_) {}
            localTermsWithCloudStatus.add(_termWithId(term, 0));
          } else {
            localTermsWithCloudStatus.add(term);
          }
        }

        _cachedTerms = [
          ...serverTerms,
          ...localTermsWithCloudStatus.where((term) {
            final key = _buildTermKey(
              term.termWord,
              term.sourceLanguage,
              term.targetLanguage,
            );
            return term.id <= 0 || !onlineKeys.contains(key);
          }),
        ];
        _syncTermKeys();
        try {
          await vocabularyRepository.updateLocalTerms(
            serverTerms.map(_mapTermToEntity).toList(),
          );
        } catch (_) {}
        emit(VocabularyLoaded(terms: _cachedTerms));
      } else {
        await _loadLocalTermsFallback(response.message);
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      await _loadLocalTermsFallback(error);
    }
  }

  Future<void> _loadLocalTermsFallback([String? errorMessage]) async {
    try {
      final localEntities = await vocabularyRepository.getLocalTerms();
      if (localEntities.isNotEmpty) {
        final localTerms = localEntities.map(_mapEntityToTerm).toList();
        final localKeys = localTerms
            .map(
              (t) =>
                  _buildTermKey(t.termWord, t.sourceLanguage, t.targetLanguage),
            )
            .toSet();
        final cachedOnly = _cachedTerms.where(
          (t) => !localKeys.contains(
            _buildTermKey(t.termWord, t.sourceLanguage, t.targetLanguage),
          ),
        );
        _cachedTerms = [...localTerms, ...cachedOnly];
        _syncTermKeys();
      }
    } catch (e, st) {
      AppLogger.warning(
        'VocabularyCubit._loadLocalTermsFallback failed',
        e,
        st,
      );
    }
    emit(VocabularyLoaded(terms: _cachedTerms, message: errorMessage));
  }

  Future<void> deleteTermById(int id) async {
    Term? term;
    for (final candidate in _onlineTerms) {
      if (candidate.id == id) {
        term = candidate;
        break;
      }
    }
    if (term == null) {
      for (final candidate in _cachedTerms) {
        if (candidate.id == id) {
          term = candidate;
          break;
        }
      }
    }
    await deleteSyncedTerm(
      term ??
          Term(
            id: id,
            termWord: '',
            termDefinitions: {},
            termExamples: {},
            exampleDefinitions: {},
          ),
    );
  }

  Future<void> deleteSyncedTerm(Term term) async {
    if (term.id <= 0) {
      await deleteLocalTerm(term);
      return;
    }

    try {
      final response = await vocabularyRepository.deleteTermById(term.id);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        emit(VocabularyLoaded(terms: _cachedTerms, message: response.message));
        return;
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(VocabularyLoaded(terms: _cachedTerms, message: error));
      return;
    }

    _onlineTerms = _onlineTerms
        .where((candidate) => candidate.id != term.id)
        .toList();
    _onlineStatusLoaded = true;
    final termKey = _buildTermKey(
      term.termWord,
      term.sourceLanguage,
      term.targetLanguage,
    );
    _cachedTerms = _cachedTerms
        .where((candidate) => candidate.id != term.id)
        .toList();
    _syncTermKeys();

    var message = '';
    try {
      await vocabularyRepository.resetLocalTermCloudStatus(term.id);
      final localEntities = await vocabularyRepository.getLocalTerms();
      for (final entity in localEntities) {
        final localTerm = _mapEntityToTerm(entity);
        if (_buildTermKey(
              localTerm.termWord,
              localTerm.sourceLanguage,
              localTerm.targetLanguage,
            ) ==
            termKey) {
          _cachedTerms.removeWhere(
            (candidate) =>
                _buildTermKey(
                  candidate.termWord,
                  candidate.sourceLanguage,
                  candidate.targetLanguage,
                ) ==
                termKey,
          );
          _cachedTerms.add(localTerm);
          break;
        }
      }
    } catch (e) {
      message =
          'Deleted the cloud copy, but could not update the local sync status: '
          '${e.toString().replaceAll('Exception: ', '')}';
    }

    emit(
      VocabularyLoaded(
        terms: List.unmodifiable(_cachedTerms),
        message: message.isEmpty ? null : message,
      ),
    );
  }

  Future<void> deleteTerm(Term term) => deleteLocalTerm(term);

  Future<void> deleteLocalTerm(Term term) async {
    final termKey = _buildTermKey(
      term.termWord,
      term.sourceLanguage,
      term.targetLanguage,
    );
    try {
      await vocabularyRepository.deleteLocalTerm(_mapTermToEntity(term));
      if (!isTermSavedOnline(
        term.termWord,
        sourceLanguage: term.sourceLanguage,
        targetLanguage: term.targetLanguage,
      )) {
        _cachedTerms.removeWhere(
          (candidate) =>
              _buildTermKey(
                candidate.termWord,
                candidate.sourceLanguage,
                candidate.targetLanguage,
              ) ==
              termKey,
        );
      }
      _syncTermKeys();
      emit(VocabularyLoaded(terms: List.unmodifiable(_cachedTerms)));
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(VocabularyLoaded(terms: _cachedTerms, message: error));
    }
  }

  Future<List<Term>> getLocalRecentTerms({int limit = 5}) async {
    final entities = await vocabularyRepository.getLocalRecentTerms(
      limit: limit,
    );
    return entities.map(_mapEntityToTerm).toList();
  }

  Future<Term?> getLocalWordOfTheDay() async {
    final entity = await vocabularyRepository.getLocalWordOfTheDay();
    return entity != null ? _mapEntityToTerm(entity) : null;
  }

  void reset() {
    _cachedTerms = [];
    _onlineTerms = [];
    _onlineStatusLoaded = false;
    _hasLoadedAllTerms = false;
    _syncTermKeys();
    emit(const VocabularyInitial());
  }
}
