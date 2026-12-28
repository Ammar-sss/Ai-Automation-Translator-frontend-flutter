import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/add_term_dialog.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/empty_message.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_term_tile.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_sort_control.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_tile.dart';

import '../../../../app_snackbar.dart';

/// All terms inside one folder.
class FolderTermsPage extends StatefulWidget {
  const new({super.key, required this.folder});

  final FolderEntity folder;

  @override
  State<FolderTermsPage> createState() => _FolderTermsPageState();
}

class _FolderTermsPageState extends State<FolderTermsPage> {
  TermSortOption _sortOption = TermSortOption.original;
  TermFormatMode _formatMode = TermFormatMode.original;
  @override
  void initState() {
    super.initState();
    unawaited(
      context.read<FolderTermsCubit>().loadTermsInFolder(widget.folder.id),
    );
    unawaited(context.read<VocabularyCubit>().getAllTerms());
  }

  Future<void> _showAddTermDialog() async {
    final term = await AddTermDialog.show(
      context,
      folderName: widget.folder.name,
    );
    if (term != null && mounted) {
      await context.read<FolderTermsCubit>().saveTermToFolder(
        term: term,
        folderId: widget.folder.id,
      );
    }
  }

  void _startPractice(List<TermEntity> terms) {
    unawaited(
      context.push(
        AppRoutes.practice,
        extra: {'folder': widget.folder, 'terms': terms},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Custom Top Navigation Bar (no standard AppBar)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.folder.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(20, min: 18, max: 24),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    BlocBuilder<FolderTermsCubit, FolderTermsState>(
                      buildWhen: (_, current) => current is FolderTermsLoaded,
                      builder: (context, state) {
                        final terms = state is FolderTermsLoaded
                            ? state.terms
                            : <TermEntity>[];
                        if (terms.isEmpty) return const SizedBox.shrink();
                        final l10n = context.l10n;
                        return FilledButton.tonalIcon(
                          onPressed: () => _startPractice(terms),
                          icon: const Icon(Icons.style_rounded, size: 18),
                          label: Text(l10n.practice),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: context.isTablet ? 800 : double.infinity,
                    ),
                    child: BlocConsumer<FolderTermsCubit, FolderTermsState>(
                      listenWhen: (_, current) => current is FolderTermsFailure,
                      listener: (context, state) {
                        if (state is FolderTermsFailure) {
                          showAppSnackBar(
                            context,
                            context.localizeErrorMessage(state.message),
                            isError: true,
                          );
                        }
                      },
                      buildWhen: (_, current) =>
                          current is FolderTermsLoading ||
                          current is FolderTermsLoaded,
                      builder: (context, state) => switch (state) {
                        FolderTermsLoading() => Skeletonizer(
                          effect: ShimmerEffect(
                            baseColor:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withValues(alpha: 0.15)
                                : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.5),
                            highlightColor:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withValues(alpha: 0.35)
                                : Theme.of(context).colorScheme.surfaceBright,
                          ),
                          child: _TermList(
                            folder: widget.folder,
                            terms: TermTile.placeholders,
                            folderId: widget.folder.id,
                            scrollable: false,
                          ),
                        ),
                        FolderTermsLoaded(:final terms) when terms.isEmpty =>
                          EmptyMessage(
                            icon: Icons.folder_open_rounded,
                            title: context.l10n.noTermsYet,
                            subtitle: context.l10n.noTermsYetSubtitle,
                            actionLabel: context.l10n.addTerm,
                            onAction: _showAddTermDialog,
                          ),
                        FolderTermsLoaded(:final terms) => _TermList(
                          folder: widget.folder,
                          terms: _sortOption.sort(terms),
                          folderId: widget.folder.id,
                          sortOption: _sortOption,
                          formatMode: _formatMode,
                          onSortChanged: (s) => setState(() => _sortOption = s),
                          onFormatChanged: (f) =>
                              setState(() => _formatMode = f),
                          onPractice: () =>
                              _startPractice(_sortOption.sort(terms)),
                        ),
                        _ => const SizedBox.shrink(),
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 88),
          child: FloatingActionButton(
            heroTag: null,
            onPressed: _showAddTermDialog,
            tooltip: context.l10n.addTerm,
            child: const Icon(Icons.add_rounded),
          ),
        ),
      ),
    );
  }
}

class _PracticeHeaderCard extends StatelessWidget {
  const new({
    required this.folder,
    required this.termCount,
    required this.onPractice,
  });

  final FolderEntity folder;
  final int termCount;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: heroGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.style_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.practiceFolderTitle(folder.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.termsReadyForReview(termCount),
                  style: text.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onPractice,
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: Text(l10n.start),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: heroEnd,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermList extends StatelessWidget {
  const new({
    required this.folder,
    required this.terms,
    required this.folderId,
    this.scrollable = true,
    this.onPractice,
    this.sortOption = TermSortOption.original,
    this.formatMode = TermFormatMode.original,
    this.onSortChanged,
    this.onFormatChanged,
  });

  final FolderEntity folder;
  final List<TermEntity> terms;
  final int folderId;
  final bool scrollable;
  final VoidCallback? onPractice;
  final TermSortOption sortOption;
  final TermFormatMode formatMode;
  final ValueChanged<TermSortOption>? onSortChanged;
  final ValueChanged<TermFormatMode>? onFormatChanged;

  @override
  Widget build(BuildContext context) {
    final showPracticeHeader = onPractice != null && terms.isNotEmpty;
    final showSortControl =
        onSortChanged != null && onFormatChanged != null && terms.isNotEmpty;
    final headerCount =
        (showPracticeHeader ? 1 : 0) + (showSortControl ? 1 : 0);
    final totalCount = headerCount + terms.length;

    return ListView.separated(
      physics: scrollable
          ? const BouncingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: totalCount,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        if (showPracticeHeader && i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _PracticeHeaderCard(
              folder: folder,
              termCount: terms.length,
              onPractice: onPractice!,
            ),
          );
        }
        final sortIndex = showPracticeHeader ? 1 : 0;
        if (showSortControl && i == sortIndex) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
            child: Row(
              children: [
                Text(
                  context.l10n.termCount(terms.length),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                TermSortFormatButton(
                  sortOption: sortOption,
                  formatMode: formatMode,
                  onSortChanged: onSortChanged!,
                  onFormatChanged: onFormatChanged!,
                ),
              ],
            ),
          );
        }
        final termIndex = i - headerCount;
        final term = terms[termIndex];
        return FolderTermTile(
          key: ValueKey(
            '${term.id}|${term.termWord}|${term.sourceLanguage}|${term.targetLanguage}',
          ),
          term: term,
          folderId: folderId,
          isOriginalFormat: formatMode.isOriginal,
        );
      },
    );
  }
}
