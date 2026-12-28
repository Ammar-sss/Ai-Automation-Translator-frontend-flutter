import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

part 'vocabulary_cubit_core.dart';
part 'vocabulary_cubit_deletion.dart';
part 'vocabulary_state.dart';

@injectable
class VocabularyCubit extends Cubit<VocabularyState>
    with _VocabularyCubitCore, _VocabularyCubitDeletion {
  new(this.vocabularyRepository) : super(const VocabularyInitial());

  @override
  final VocabularyRepository vocabularyRepository;

  Future<TermEntity?> findSyncedTerm({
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

    final result = await vocabularyRepository.findSyncedTerm(
      termWord: termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    if (isClosed) return null;
    return await result.match(
      (failure) {
        emit(VocabularyLoaded(terms: _cachedTerms, message: failure.message));
        return null;
      },
      (entity) {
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

        _replaceOnlineTerm(entity);
        emit(VocabularyLoaded(terms: _cachedTerms));
        return entity;
      },
    );
  }

  Future<TermEntity?> confirmTermSave(TermEntity term) async {
    emit(VocabularyLoaded(terms: _cachedTerms, isSaving: true));
    final result = await vocabularyRepository.confirmTermSave(
      termWord: term.termWord,
      sourceLanguage: term.sourceLanguage ?? '',
      targetLanguage: term.targetLanguage ?? '',
      definitions: term.definitions,
      exampleSentence: _firstNonBlank(term.examples) ?? '',
      exampleDefinition: _firstNonBlank(term.exampleDefinitions) ?? '',
    );
    if (isClosed) return null;

    AppFailure? conflict;
    var termWithLangs = _localTermForSave(term);
    result.match((failure) {
      if (failure.statusCode == 409) {
        conflict = failure;
      } else {
        AppLogger.warning(
          'VocabularyCubit.confirmTermSave keeping an unsynced local copy',
          failure,
        );
      }
    }, (savedTerm) => termWithLangs = savedTerm);
    if (conflict != null) {
      final duplicate = await findSyncedTerm(
        termWord: term.termWord,
        sourceLanguage: term.sourceLanguage ?? '',
        targetLanguage: term.targetLanguage ?? '',
        forceRefresh: true,
      );
      if (duplicate != null) return null;
      emit(VocabularyLoaded(terms: _cachedTerms, message: conflict!.message));
      return null;
    }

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
    if (result.isRight()) {
      final localSaveResult = await vocabularyRepository.updateLocalTerm(
        termWithLangs,
      );
      localSaveResult.match(
        (failure) => AppLogger.warning(
          'VocabularyCubit.confirmTermSave local cache update failed',
          failure,
        ),
        (_) {},
      );
    }

    emit(VocabularyLoaded(terms: _cachedTerms, savedTerm: termWithLangs));
    return termWithLangs;
  }

  int _generation = 0;
  DateTime? _loadedAt;

  Future<void> getAllTerms({bool force = false}) {
    final activeRequest = _allTermsRequest;
    if (activeRequest != null) return activeRequest;
    final fresh =
        _loadedAt != null &&
        DateTime.now().difference(_loadedAt!) < const Duration(minutes: 10);
    if (!force && fresh && _hasLoadedAllTerms) return Future<void>.value();

    final request = _fetchAllTerms();
    _allTermsRequest = request;
    return request.whenComplete(() {
      if (identical(_allTermsRequest, request)) _allTermsRequest = null;
    });
  }

  Future<void> _fetchAllTerms() async {
    final gen = _generation;
    final localResult = await vocabularyRepository.getLocalTerms();
    if (isClosed || gen != _generation) return;
    localResult.match(
      (failure) => AppLogger.warning(
        'VocabularyCubit._fetchAllTerms local cache read failed',
        failure,
      ),
      (terms) {
        _cachedTerms = terms;
        if (!_hasLoadedAllTerms) {
          _onlineTerms = terms.where((t) => t.id > 0).toList();
        }
        _syncTermKeys();
        emit(VocabularyLoaded(terms: _cachedTerms, isLoading: true));
      },
    );

    final serverResult = await vocabularyRepository.getAllTerms();
    if (isClosed || gen != _generation) return;
    await serverResult.match<Future<void>>(
      (failure) => _loadLocalTermsFallback(failure.message),
      (serverTerms) async {
        if (isClosed || gen != _generation) return;
        _hasLoadedAllTerms = true;
        _loadedAt = DateTime.now();
        _cachedTerms = serverTerms;
        _onlineTerms = serverTerms.where((term) => term.id > 0).toList();
        _onlineStatusLoaded = true;
        _syncTermKeys();
        emit(VocabularyLoaded(terms: _cachedTerms));
      },
    );
  }

  Future<void> _loadLocalTermsFallback([String? errorMessage]) async {
    final localResult = await vocabularyRepository.getLocalTerms();
    await localResult.match<Future<void>>(
      (failure) async {
        AppLogger.warning(
          'VocabularyCubit._loadLocalTermsFallback failed',
          failure,
        );
      },
      (localTerms) async {
        if (localTerms.isNotEmpty) {
          final localKeys = localTerms
              .map(
                (t) => _buildTermKey(
                  t.termWord,
                  t.sourceLanguage,
                  t.targetLanguage,
                ),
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
      },
    );
    emit(VocabularyLoaded(terms: _cachedTerms, message: errorMessage));
  }

  Future<Either<AppFailure, List<TermEntity>>> getLocalRecentTerms({
    int limit = 5,
  }) => vocabularyRepository.getLocalRecentTerms(limit: limit);

  Future<Either<AppFailure, TermEntity?>> getLocalWordOfTheDay() =>
      vocabularyRepository.getLocalWordOfTheDay();

  void reset() {
    _generation++;
    _allTermsRequest = null;
    _cachedTerms = [];
    _onlineTerms = [];
    _onlineStatusLoaded = false;
    _hasLoadedAllTerms = false;
    _loadedAt = null;
    _syncTermKeys();
    emit(const VocabularyInitial());
  }
}
