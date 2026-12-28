import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/rtl_helper.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/di/injection.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/usecases/sync_term_use_case.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

part 'term_tile_sync.dart';

/// Shared row used by both the folder page and the synced page.
class TermTile extends StatefulWidget {
  const new({
    super.key,
    required this.term,
    this.onTap,
    this.trailing,
    this.folderId,
    this.showDeleteAction = false,
    this.showLanguageBadge = true,
    this.isOriginalFormat = true,
    this.onDelete,
  });

  final TermEntity term;
  final VoidCallback? onTap;
  final Widget? trailing;
  final int? folderId;
  final bool showDeleteAction;
  final bool showLanguageBadge;
  final bool isOriginalFormat;
  final VoidCallback? onDelete;

  static const radius = BorderRadius.all(Radius.circular(16));

  /// Built once, reused by every skeleton/loading state.
  static final List<TermEntity> placeholders = List.generate(
    5,
    (i) => TermEntity(
      id: i,
      termWord: 'Loading term',
      sourceLanguage: 'en',
      targetLanguage: 'es',
      definitions: {'Definition'},
      examples: {'Example sentence'},
      exampleDefinitions: {'Example definition'},
    ),
  );

  @override
  State<TermTile> createState() => _TermTileState();
}

class _TermTileState extends State<TermTile> with _TermTileSyncMixin {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final isPlaceholder = widget.term.termWord == 'Loading term';

    final definitionsText = widget.term.definitions.isNotEmpty
        ? widget.term.definitions.first
        : '';

    final sourceIsRtl = isRtlText(
      widget.term.sourceLanguage,
      widget.term.termWord,
    );
    final targetIsRtl = isRtlText(widget.term.targetLanguage, definitionsText);

    final hasLanguages =
        widget.showLanguageBadge &&
        !isPlaceholder &&
        (widget.term.sourceLanguage?.trim().isNotEmpty ?? false) &&
        (widget.term.targetLanguage?.trim().isNotEmpty ?? false);

    final effectiveOnDelete =
        widget.onDelete ??
        (widget.showDeleteAction
            ? () {
                unawaited(
                  context.read<VocabularyCubit>().deleteLocalTerm(widget.term),
                );
              }
            : null);

    Widget buildTermTitle({double fontSize = 17}) => SizedBox(
      width: double.infinity,
      child: Text(
        widget.term.termWord,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700),
        textDirection: sourceIsRtl ? TextDirection.rtl : TextDirection.ltr,
        textAlign: sourceIsRtl ? TextAlign.right : TextAlign.left,
      ),
    );

    Widget cardContent = Material(
      color: panelFill(context),
      shape: RoundedRectangleBorder(
        borderRadius: widget.isOriginalFormat
            ? TermTile.radius
            : const BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: panelBorder(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: widget.isOriginalFormat
              ? const EdgeInsets.all(16)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: widget.isOriginalFormat
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hasLanguages) ...[
                      Row(
                        children: [
                          _LanguagePairBadge(
                            sourceLanguage: widget.term.sourceLanguage!,
                            targetLanguage: widget.term.targetLanguage!,
                            isDark: isDark,
                          ),
                          const Spacer(),
                          if (widget.trailing != null) ...[
                            widget.trailing!,
                            const SizedBox(width: 8),
                          ],
                          _buildSyncBadge(context),
                        ],
                      ),
                      const SizedBox(height: 10),
                      buildTermTitle(),
                    ] else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: buildTermTitle()),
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
                    ],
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
                        textDirection: targetIsRtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        textAlign: targetIsRtl
                            ? TextAlign.right
                            : TextAlign.left,
                      ),
                    ],
                  ],
                )
              : Row(
                  children: [
                    if (hasLanguages) ...[
                      _LanguagePairBadge(
                        sourceLanguage: widget.term.sourceLanguage!,
                        targetLanguage: widget.term.targetLanguage!,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          buildTermTitle(fontSize: 15),
                          if (definitionsText.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              definitionsText,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: targetIsRtl
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: 6),
                      widget.trailing!,
                    ],
                    if (!isPlaceholder) ...[
                      const SizedBox(width: 6),
                      _buildSyncBadge(context),
                    ],
                  ],
                ),
        ),
      ),
    );

    if (effectiveOnDelete != null) {
      cardContent = Slidable(
        key: ValueKey(
          'slidable_${widget.term.id}_${widget.term.termWord}_'
          '${widget.term.sourceLanguage}_${widget.term.targetLanguage}',
        ),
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

class _LanguagePairBadge extends StatelessWidget {
  const new({
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.isDark,
  });

  final String sourceLanguage;
  final String targetLanguage;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sourceCode = TranslationLanguage.shortCodeFor(sourceLanguage);
    final targetCode = TranslationLanguage.shortCodeFor(targetLanguage);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: panelBorder(context)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            '$sourceCode → $targetCode',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
