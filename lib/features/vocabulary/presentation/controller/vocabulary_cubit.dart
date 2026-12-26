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

    emit(VocabularyLoaded(terms: _cachedTerms, savedTerm: termWithLangs));
    return termWithLangs;
  }

  Future<TermEntity?> updateSyncedTerm({
    required int id,
    required TermEntity term,
    int? folderId,
  }) async {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'Must be a positive online term ID.');
    }
    emit(VocabularyLoaded(terms: _cachedTerms, isSaving: true));
    final result = await vocabularyRepository.updateSyncedTerm(
      id: id,
      termWord: term.termWord,
      sourceLanguage: term.sourceLanguage ?? '',
      targetLanguage: term.targetLanguage ?? '',
      definitions: term.definitions,
      exampleSentence: _firstNonBlank(term.examples) ?? '',
      exampleDefinition: _firstNonBlank(term.exampleDefinitions) ?? '',
    );
    if (isClosed) return null;
    return await result.match<Future<TermEntity?>>(
      (failure) async {
        emit(VocabularyLoaded(terms: _cachedTerms, message: failure.message));
        return null;
      },
      (updatedTerm) async {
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
        final localUpdate = await vocabularyRepository.updateLocalTerm(
          updatedTerm,
        );
        localUpdate.match(
          (failure) => AppLogger.warning(
            'VocabularyCubit.updateSyncedTerm local cache update failed',
            failure,
          ),
          (_) {},
        );
        if (folderId != null) {
          final folderUpdate = await vocabularyRepository
              .updateLocalTermInFolder(updatedTerm, folderId: folderId);
          folderUpdate.match(
            (failure) => AppLogger.warning(
              'VocabularyCubit.updateSyncedTerm folder cache update failed',
              failure,
            ),
            (_) {},
          );
        }

        emit(VocabularyLoaded(terms: _cachedTerms, savedTerm: updatedTerm));
        return updatedTerm;
      },
    );
  }

  Future<void> getTermById(int id) async {
    emit(VocabularyLoaded(terms: _cachedTerms, isLoading: true));
    final result = await vocabularyRepository.getTermById(id);
    if (isClosed) return;
    result.match(
      (failure) =>
          emit(VocabularyLoaded(terms: _cachedTerms, message: failure.message)),
      (term) => emit(TermDetailLoaded(terms: _cachedTerms, term: term)),
    );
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
    var localTerms = <TermEntity>[];
    final localResult = await vocabularyRepository.getLocalTerms();
    localResult.match(
      (failure) => AppLogger.warning(
        'VocabularyCubit._fetchAllTerms local cache read failed',
        failure,
      ),
      (terms) => localTerms = terms,
    );

    _cachedTerms = localTerms;
    _syncTermKeys();
    emit(VocabularyLoaded(terms: _cachedTerms, isLoading: true));

    final serverResult = await vocabularyRepository.getAllTerms();
    await serverResult.match<Future<void>>(
      (failure) => _loadLocalTermsFallback(failure.message),
      (serverTerms) async {
        _hasLoadedAllTerms = true;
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
        final localTermsWithCloudStatus = <TermEntity>[];
        for (final term in localTerms) {
          final key = _buildTermKey(
            term.termWord,
            term.sourceLanguage,
            term.targetLanguage,
          );
          if (term.id > 0 && !onlineKeys.contains(key)) {
            final resetResult = await vocabularyRepository
                .resetLocalTermCloudStatus(term.id);
            final reset = resetResult.match((failure) {
              AppLogger.warning(
                'VocabularyCubit._fetchAllTerms failed to reset local sync status',
                failure,
              );
              return false;
            }, (_) => true);
            localTermsWithCloudStatus.add(reset ? _termWithId(term, 0) : term);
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
        final updateResult = await vocabularyRepository.updateLocalTerms(
          serverTerms,
        );
        updateResult.match(
          (failure) => AppLogger.warning(
            'VocabularyCubit._fetchAllTerms local cache update failed',
            failure,
          ),
          (_) {},
        );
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
    _cachedTerms = [];
    _onlineTerms = [];
    _onlineStatusLoaded = false;
    _hasLoadedAllTerms = false;
    _syncTermKeys();
    emit(const VocabularyInitial());
  }
}
