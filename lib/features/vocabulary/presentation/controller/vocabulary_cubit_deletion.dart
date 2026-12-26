part of 'vocabulary_cubit.dart';

mixin _VocabularyCubitDeletion on _VocabularyCubitCore {
  Future<void> deleteTermById(int id) async {
    TermEntity? term;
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
          TermEntity(
            id: id,
            termWord: '',
            definitions: {},
            examples: {},
            exampleDefinitions: {},
          ),
    );
  }

  Future<void> deleteSyncedTerm(TermEntity term) async {
    if (term.id <= 0) {
      await deleteLocalTerm(term);
      return;
    }

    final deleteResult = await vocabularyRepository.deleteTermById(term.id);
    final deleteFailure = deleteResult.match<AppFailure?>(
      (failure) => failure,
      (_) => null,
    );
    if (deleteFailure != null) {
      emit(
        VocabularyLoaded(terms: _cachedTerms, message: deleteFailure.message),
      );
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
    final resetResult = await vocabularyRepository.resetLocalTermCloudStatus(
      term.id,
    );
    await resetResult.match<Future<void>>(
      (failure) async {
        message =
            'Deleted the cloud copy, but could not update the local sync status: '
            '${failure.message}';
      },
      (_) async {
        final localResult = await vocabularyRepository.getLocalTerms();
        localResult.match(
          (failure) {
            message =
                'Deleted the cloud copy, but could not update the local sync status: '
                '${failure.message}';
          },
          (localEntities) {
            for (final localTerm in localEntities) {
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
          },
        );
      },
    );

    emit(
      VocabularyLoaded(
        terms: List.unmodifiable(_cachedTerms),
        message: message.isEmpty ? null : message,
      ),
    );
  }

  Future<void> deleteTerm(TermEntity term) => deleteLocalTerm(term);

  Future<void> deleteLocalTerm(TermEntity term) async {
    final termKey = _buildTermKey(
      term.termWord,
      term.sourceLanguage,
      term.targetLanguage,
    );
    final result = await vocabularyRepository.deleteLocalTerm(term);
    result.match(
      (failure) {
        emit(VocabularyLoaded(terms: _cachedTerms, message: failure.message));
      },
      (_) {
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
      },
    );
  }
}
