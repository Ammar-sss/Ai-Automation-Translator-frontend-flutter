import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/util/rtl_helper.dart';
import 'package:smart_translator_test/core/widgets/pulsing_dot.dart';
import 'package:smart_translator_test/core/widgets/radio_wave_dot.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/usecases/sync_term_use_case.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

enum _SyncStatus { synced, syncing, notSynced, error }

/// Shared row used by both the folder page and the synced page.
class TermTile extends StatefulWidget {
  final Term term;
  final VoidCallback? onTap;
  final Widget? trailing;

  const TermTile({super.key, required this.term, this.onTap, this.trailing});

  static const radius = BorderRadius.all(Radius.circular(16));

  /// Built once, reused by every skeleton/loading state.
  static final List<Term> placeholders = List.generate(
    5,
    (i) => Term(
      id: i,
      termWord: 'Loading term',
      sourceLanguage: 'en',
      targetLanguage: 'es',
      termDefinitions: {TermDefinition(id: 0, definition: 'Definition')},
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

  @override
  void initState() {
    super.initState();
    _checkInitialSyncStatus();
  }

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

  void _checkInitialSyncStatus() {
    if (widget.term.id > 0) {
      _syncStatus = _SyncStatus.synced;
    } else {
      try {
        final vocabCubit = context.read<VocabularyCubit>();
        if (vocabCubit.isTermSavedOnline(
          widget.term.termWord,
          sourceLanguage: widget.term.sourceLanguage,
          targetLanguage: widget.term.targetLanguage,
        )) {
          _syncStatus = _SyncStatus.synced;
        }
      } catch (_) {
        // Ignored if VocabularyCubit not available in tree
      }
    }
  }

  Future<void> _syncTerm() async {
    if (_syncStatus == _SyncStatus.syncing) return;

    // 1. Check network connectivity via NetworkCubit if available
    try {
      final networkCubit = context.read<NetworkCubit>();
      if (!networkCubit.state.isConnected) {
        showAppSnackBar(
          context,
          'No internet connection. Please check your network.',
          isError: true,
        );
        setState(() {
          _syncStatus = _SyncStatus.error;
        });
        return;
      }
    } on ProviderNotFoundException {
      // Optional in isolated widget tests without NetworkCubit.
    } catch (e, st) {
      AppLogger.warning('TermTile._syncTerm network check failed', e, st);
    }

    // 2. Check server status using ServerHealthCubit (just like ServerStatusIndicator)
    ServerHealthCubit? serverHealthCubit;
    try {
      serverHealthCubit = context.read<ServerHealthCubit>();
    } on ProviderNotFoundException {
      // Optional in isolated widget tests without ServerHealthCubit.
    } catch (e, st) {
      AppLogger.warning('TermTile._syncTerm health check lookup failed', e, st);
    }

    final bool isSleeping = serverHealthCubit?.state is ServerSleeping;
    if (isSleeping && serverHealthCubit != null) {
      serverHealthCubit.wakeServer();
    }

    // Set UI to syncing (shows pulsing amber dot like ServerStatusIndicator waking up)
    setState(() {
      _syncStatus = _SyncStatus.syncing;
    });

    try {
      final vocabCubit = context.read<VocabularyCubit>();
      final syncUseCase = SyncTermUseCase(vocabCubit.vocabularyRepository);
      await syncUseCase.execute(_mapTermToEntity(widget.term));

      if (mounted) {
        setState(() {
          _syncStatus = _SyncStatus.synced;
        });
        showAppSnackBar(
          context,
          'Synced "${widget.term.termWord}" online successfully',
        );
      }
    } catch (e) {
      serverHealthCubit?.wakeServer();

      if (mounted) {
        setState(() {
          _syncStatus = _SyncStatus.error;
        });

        final rawError = e.toString().replaceAll("Exception: ", "");
        final String errorMessage =
            'Sync failed: $rawError (Server might be waking up, please retry)';

        showAppSnackBar(context, errorMessage, isError: true);
      }
    }
  }

  Widget _buildSyncBadge(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPlaceholder = widget.term.termWord == 'Loading term';
    if (isPlaceholder) return const SizedBox.shrink();

    final Color dotColor;
    final Color textColor;
    final Color backgroundColor;
    final String text;
    final bool isSynced = _syncStatus == _SyncStatus.synced;
    final bool isSyncing = _syncStatus == _SyncStatus.syncing;
    final bool isError = _syncStatus == _SyncStatus.error;
    final VoidCallback? onTap;

    if (isSynced) {
      dotColor = Colors.green;
      textColor = scheme.onSurface;
      backgroundColor = scheme.surfaceContainerHigh;
      text = 'Synced';
      onTap = null;
    } else if (isSyncing) {
      dotColor = Colors.amber;
      textColor = scheme.onSurface;
      backgroundColor = scheme.surfaceContainerHigh;
      text = 'Syncing…';
      onTap = null;
    } else if (isError) {
      dotColor = scheme.error;
      textColor = scheme.error;
      backgroundColor = scheme.errorContainer.withValues(alpha: 0.35);
      text = 'Failed';
      onTap = _syncTerm;
    } else {
      dotColor = Colors.amber;
      textColor = scheme.onSurfaceVariant;
      backgroundColor = scheme.surfaceContainerHigh;
      text = 'Tap to sync';
      onTap = _syncTerm;
    }

    Widget buildDot() {
      if (isSyncing) {
        return RadioWaveDot(color: dotColor, size: 10);
      }
      if (isSynced || isError) {
        return PulsingDot(color: dotColor, size: 8);
      }
      return PulsingDot(color: dotColor, size: 8);
    }

    return BlocListener<VocabularyCubit, VocabularyState>(
      listenWhen: (prev, current) => _syncStatus != _SyncStatus.synced,
      listener: (context, state) {
        final vocabCubit = context.read<VocabularyCubit>();
        if (vocabCubit.isTermSavedOnline(
          widget.term.termWord,
          sourceLanguage: widget.term.sourceLanguage,
          targetLanguage: widget.term.targetLanguage,
        )) {
          if (_syncStatus != _SyncStatus.synced) {
            setState(() {
              _syncStatus = _SyncStatus.synced;
            });
            final onlineTerm = vocabCubit.getSavedOnlineTerm(
              widget.term.termWord,
              sourceLanguage: widget.term.sourceLanguage,
              targetLanguage: widget.term.targetLanguage,
            );
            if (onlineTerm != null && onlineTerm.id > 0) {
              vocabCubit.vocabularyRepository.updateLocalTerm(
                _mapTermToEntity(onlineTerm),
              );
            }
          }
        }
      },
      child: Semantics(
        button: onTap != null,
        label: 'Sync status: $text',
        child: Material(
          color: backgroundColor,
          shape: const StadiumBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  buildDot(),
                  const SizedBox(width: 6),
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Slidable(
        key: ValueKey(widget.term.id),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) {
                context.read<VocabularyCubit>().deleteTermById(widget.term.id);
              },
              backgroundColor: scheme.errorContainer,
              foregroundColor: scheme.onErrorContainer,
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(16),
              ),
            ),
          ],
        ),
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: TermTile.radius,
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
        ),
      ),
    );
  }
}
