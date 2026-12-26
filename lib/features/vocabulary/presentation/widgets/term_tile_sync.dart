part of 'term_tile.dart';

enum _SyncStatus { synced, syncing, notSynced, error }

mixin _TermTileSyncMixin on State<TermTile> {
  _SyncStatus _syncStatus = _SyncStatus.notSynced;
  bool _keepLocalOnly = false;

  @override
  void initState() {
    super.initState();
    _checkInitialSyncStatus();
  }

  void _checkInitialSyncStatus() {
    try {
      final vocabCubit = context.read<VocabularyCubit>();
      final isOnlineSaved = vocabCubit.isTermSavedOnline(
        widget.term.termWord,
        sourceLanguage: widget.term.sourceLanguage,
        targetLanguage: widget.term.targetLanguage,
      );

      if (isOnlineSaved) {
        if (_syncStatus != _SyncStatus.synced && mounted) {
          setState(() => _syncStatus = _SyncStatus.synced);
        }
      } else {
        if (_syncStatus == _SyncStatus.synced && mounted && !_keepLocalOnly) {
          setState(() => _syncStatus = _SyncStatus.notSynced);
        }
      }
    } on Object {
      // Keep current status on error
    }
  }

  Future<void> _syncTerm() async {
    if (_syncStatus == _SyncStatus.syncing) return;

    // 1. Check server status using ServerHealthCubit (just like ServerStatusIndicator)
    ServerHealthCubit? serverHealthCubit;
    try {
      serverHealthCubit = context.read<ServerHealthCubit>();
    } on ProviderNotFoundException {
      // Optional in isolated widget tests without ServerHealthCubit.
    } on Object catch (e, st) {
      AppLogger.warning('TermTile._syncTerm health check lookup failed', e, st);
    }

    final isSleeping = serverHealthCubit?.state is ServerSleeping;
    if (isSleeping && serverHealthCubit != null) {
      unawaited(serverHealthCubit.wakeServer());
    }

    // Set UI to syncing (shows pulsing amber dot like ServerStatusIndicator waking up)
    setState(() {
      _syncStatus = _SyncStatus.syncing;
    });

    try {
      final vocabCubit = context.read<VocabularyCubit>();
      final existingTerm = await vocabCubit.findSyncedTerm(
        termWord: widget.term.termWord,
        sourceLanguage: widget.term.sourceLanguage ?? '',
        targetLanguage: widget.term.targetLanguage ?? '',
      );
      if (existingTerm != null) {
        if (mounted) {
          setState(() {
            _keepLocalOnly = false;
            _syncStatus = _SyncStatus.synced;
          });
          showAppSnackBar(
            context,
            context.l10n.syncedOnlineSuccess(widget.term.termWord),
          );
        }
        return;
      }

      final syncedTerm = await vocabCubit.confirmTermSave(widget.term);
      if (syncedTerm == null) {
        final duplicate = vocabCubit.getSavedOnlineTerm(
          widget.term.termWord,
          sourceLanguage: widget.term.sourceLanguage,
          targetLanguage: widget.term.targetLanguage,
        );
        if (duplicate != null) {
          if (mounted) {
            setState(() {
              _keepLocalOnly = false;
              _syncStatus = _SyncStatus.synced;
            });
            showAppSnackBar(
              context,
              context.l10n.syncedOnlineSuccess(widget.term.termWord),
            );
          }
          return;
        }
        throw StateError('The synced duplicate could not be retrieved.');
      }

      final isReallySynced =
          syncedTerm.id > 0 ||
          vocabCubit.isTermSavedOnline(
            syncedTerm.termWord,
            sourceLanguage: syncedTerm.sourceLanguage,
            targetLanguage: syncedTerm.targetLanguage,
          );

      if (mounted) {
        setState(() {
          _keepLocalOnly = false;
          _syncStatus = isReallySynced ? _SyncStatus.synced : _SyncStatus.error;
        });
        if (isReallySynced) {
          showAppSnackBar(
            context,
            context.l10n.syncedOnlineSuccess(widget.term.termWord),
          );
        } else {
          showAppSnackBar(
            context,
            context.l10n.syncFailedRetry('Server error or unavailable'),
            isError: true,
          );
        }
      }
    } on Object catch (e) {
      if (serverHealthCubit != null) {
        unawaited(serverHealthCubit.wakeServer());
      }

      if (mounted) {
        setState(() {
          _syncStatus = _SyncStatus.error;
        });

        final rawError = e.toString().replaceAll('Exception: ', '');
        final errorMessage = context.l10n.syncFailedRetry(rawError);

        showAppSnackBar(context, errorMessage, isError: true);
      }
    }
  }

  Widget _buildSyncBadge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final isPlaceholder = widget.term.termWord == 'Loading term';
    if (isPlaceholder) return const SizedBox.shrink();

    final isSynced = _syncStatus == _SyncStatus.synced;
    final isSyncing = _syncStatus == _SyncStatus.syncing;
    final isError = _syncStatus == _SyncStatus.error;

    final Widget badge;
    if (isSynced) {
      badge = Semantics(
        button: true,
        label: l10n.syncStatusLabel(l10n.synced),
        child: Tooltip(
          message: l10n.syncStatusLabel(l10n.synced),
          child: Material(
            color: scheme.secondary.withValues(alpha: 0.15),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _syncTerm,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: scheme.secondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else if (isSyncing) {
      badge = Material(
        color: scheme.surfaceContainerHigh,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Lottie.asset(
              'assets/animations/system-outline-4022-spinner-half-circles-hover-pinch.json',
              width: 30,
              height: 30,
              delegates: LottieDelegates(
                values: [
                  ValueDelegate.colorFilter([
                    '**',
                  ], value: ColorFilter.mode(scheme.tertiary, BlendMode.srcIn)),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      // Not synced / error (idle yellow sync button)
      badge = Semantics(
        button: true,
        label: l10n.syncStatusLabel(l10n.tapToSync),
        child: Tooltip(
          message: l10n.tapToSync,
          child: Material(
            color: isError
                ? scheme.errorContainer.withValues(alpha: 0.35)
                : scheme.surfaceContainerHigh,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _syncTerm,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Icon(
                    Icons.cloud_upload_outlined,
                    size: 19,
                    color: isError ? scheme.error : scheme.tertiary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return BlocListener<VocabularyCubit, VocabularyState>(
      listenWhen: (_, current) => current is VocabularyLoaded,
      listener: (context, state) => _checkInitialSyncStatus(),
      child: badge,
    );
  }
}
