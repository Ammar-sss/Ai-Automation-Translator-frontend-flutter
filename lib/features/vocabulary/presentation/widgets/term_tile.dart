import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/rtl_helper.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

enum _SyncStatus { synced, syncing, notSynced, error }

/// Shared row used by both the folder page and the synced page.
class TermTile extends StatefulWidget {
  const new({
    super.key,
    required this.term,
    this.onTap,
    this.trailing,
    this.folderId,
    this.showDeleteAction = false,
    this.onDelete,
  });

  final Term term;
  final VoidCallback? onTap;
  final Widget? trailing;
  final int? folderId;
  final bool showDeleteAction;
  final VoidCallback? onDelete;

  static const radius = BorderRadius.all(Radius.circular(16));

  /// Built once, reused by every skeleton/loading state.
  static final List<Term> placeholders = List.generate(
    5,
    (i) => Term(
      id: i,
      termWord: 'Loading term',
      sourceLanguage: 'en',
      targetLanguage: 'es',
      termDefinitions: {const TermDefinition(id: 0, definition: 'Definition')},
      termExamples: {Example(id: 0, exampleSentence: 'Example sentence')},
      exampleDefinitions: {
        ExampleDefinition(id: 0, exampleDefinition: 'Example definition'),
      },
    ),
  );

  @override
  State<TermTile> createState() => _TermTileState();
}

class _TermTileState extends State<TermTile> {
  _SyncStatus _syncStatus = _SyncStatus.notSynced;
  bool _keepLocalOnly = false;
  StreamSubscription<VocabularyState>? _vocabSubscription;

  @override
  void initState() {
    super.initState();
    _checkInitialSyncStatus();
    try {
      final vocabCubit = context.read<VocabularyCubit>();
      _vocabSubscription = vocabCubit.stream.listen((state) {
        if (mounted) {
          _checkInitialSyncStatus();
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _vocabSubscription?.cancel();
    super.dispose();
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
    } catch (_) {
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
    } catch (e, st) {
      AppLogger.warning('TermTile._syncTerm health check lookup failed', e, st);
    }

    final isSleeping = serverHealthCubit?.state is ServerSleeping;
    if (isSleeping && serverHealthCubit != null) {
      serverHealthCubit.wakeServer();
    }

    // Set UI to syncing (shows pulsing amber dot like ServerStatusIndicator waking up)
    setState(() {
      _syncStatus = _SyncStatus.syncing;
    });

    try {
      final vocabCubit = context.read<VocabularyCubit>();
      final saveRequest = _saveRequestForTerm(widget.term);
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

      final syncedTerm = await vocabCubit.confirmTermSave(saveRequest);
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
    } catch (e) {
      serverHealthCubit?.wakeServer();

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

  String? _firstNonBlank(Iterable<String> values) {
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  SaveTermRequest _saveRequestForTerm(Term term) => SaveTermRequest(
    termWord: term.termWord,
    sourceLanguage: TranslationLanguage.values.firstWhere(
      (language) => language.backendValue == term.sourceLanguage,
      orElse: () => TranslationLanguage.english,
    ),
    targetLanguage: TranslationLanguage.values.firstWhere(
      (language) => language.backendValue == term.targetLanguage,
      orElse: () => TranslationLanguage.arabic,
    ),
    termDefinitions: term.termDefinitions.map((d) => d.definition).toSet(),
    exampleSentence: _firstNonBlank(
      term.termExamples.map((example) => example.exampleSentence),
    ),
    exampleDefinition: _firstNonBlank(
      term.exampleDefinitions.map((definition) => definition.exampleDefinition),
    ),
  );

  Widget _buildSyncBadge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final isPlaceholder = widget.term.termWord == 'Loading term';
    if (isPlaceholder) return const SizedBox.shrink();

    final isSynced = _syncStatus == _SyncStatus.synced;
    final isSyncing = _syncStatus == _SyncStatus.syncing;
    final isError = _syncStatus == _SyncStatus.error;

    if (isSynced) {
      return BlocListener<VocabularyCubit, VocabularyState>(
        listenWhen: (_, current) => current is VocabularyLoaded,
        listener: (context, state) {
          final vocabCubit = context.read<VocabularyCubit>();
          final onlineTerm = vocabCubit.getSavedOnlineTerm(
            widget.term.termWord,
            sourceLanguage: widget.term.sourceLanguage,
            targetLanguage: widget.term.targetLanguage,
          );
          if (onlineTerm == null && vocabCubit.onlineStatusLoaded) {
            setState(() {
              _keepLocalOnly = false;
              _syncStatus = _SyncStatus.notSynced;
            });
          }
        },
        child: Semantics(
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
        ),
      );
    }

    if (isSyncing) {
      return Material(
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
    }

    // Not synced / error (idle yellow sync button)
    return BlocListener<VocabularyCubit, VocabularyState>(
      listenWhen: (_, current) => current is VocabularyLoaded,
      listener: (context, state) {
        final vocabCubit = context.read<VocabularyCubit>();
        final onlineTerm = vocabCubit.getSavedOnlineTerm(
          widget.term.termWord,
          sourceLanguage: widget.term.sourceLanguage,
          targetLanguage: widget.term.targetLanguage,
        );
        if (onlineTerm != null && widget.term.id > 0 && !_keepLocalOnly) {
          if (_syncStatus != _SyncStatus.synced) {
            setState(() {
              _syncStatus = _SyncStatus.synced;
            });
          }
        }
      },
      child: Semantics(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPlaceholder = widget.term.termWord == 'Loading term';

    final definitionsText = widget.term.termDefinitions.isNotEmpty
        ? widget.term.termDefinitions.first.definition
        : '';

    final isRtl = isRtlText(widget.term.sourceLanguage, widget.term.termWord);

    final effectiveOnDelete =
        widget.onDelete ??
        (widget.showDeleteAction
            ? () {
                context.read<VocabularyCubit>().deleteLocalTerm(widget.term);
              }
            : null);

    Widget cardContent = Material(
      color: panelFill(context),
      shape: RoundedRectangleBorder(
        borderRadius: TermTile.radius,
        side: BorderSide(color: panelBorder(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: wrapRtl(
            langCode: widget.term.sourceLanguage,
            text: widget.term.termWord,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.term.termWord,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: isRtl ? TextAlign.right : TextAlign.left,
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      widget.trailing!,
                      const SizedBox(width: 4),
                    ],
                    if (!isPlaceholder) ...[
                      const SizedBox(width: 8),
                      _buildSyncBadge(context),
                    ],
                  ],
                ),
                if (definitionsText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    definitionsText,
                    style: TextStyle(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: isRtl ? TextAlign.right : TextAlign.left,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (effectiveOnDelete != null) {
      cardContent = Slidable(
        key: ValueKey('slidable_${widget.term.id}_${widget.term.termWord}'),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.28,
          children: [
            CustomSlidableAction(
              onPressed: (_) => effectiveOnDelete(),
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              borderRadius: const BorderRadiusDirectional.horizontal(
                end: Radius.circular(16),
              ).resolve(Directionality.of(context)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    color: scheme.onError,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.delete,
                    style: TextStyle(
                      color: scheme.onError,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        child: cardContent,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: cardContent,
    );
  }
}
