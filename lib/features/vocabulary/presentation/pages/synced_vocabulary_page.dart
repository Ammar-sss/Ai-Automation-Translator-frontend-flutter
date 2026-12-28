import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/vocabulary_detail.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/empty_message.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_picker_sheet.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_sort_control.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_tile.dart';

import '../../../../app_snackbar.dart';

class SyncedVocabularyPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SyncedVocabularyPage> createState() => _SyncedVocabularyPageState();
}

class _SyncedVocabularyPageState extends State<SyncedVocabularyPage> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedPairKey;
  TermSortOption _sortOption = TermSortOption.original;
  TermFormatMode _formatMode = TermFormatMode.original;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<VocabularyCubit>().getAllTerms());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = value.trim().toLowerCase());
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _refresh() async {
    final cubit = context.read<VocabularyCubit>();
    final done = cubit.stream.firstWhere(
      (s) => (s is VocabularyLoaded && !s.isLoading) || s is VocabularyFailure,
    );
    unawaited(cubit.getAllTerms(force: true));
    await done.timeout(
      const Duration(seconds: 8),
      onTimeout: () => cubit.state,
    );
  }

  Future<void> _saveToFolder(TermEntity term) async {
    final folder = await FolderPickerSheet.show(
      context,
      termWord: term.termWord,
      sourceLanguage: term.sourceLanguage,
      targetLanguage: term.targetLanguage,
    );
    if (folder == null || !mounted) return;

    try {
      await context.read<FolderTermsCubit>().saveTermToFolder(
        term: term,
        folderId: folder.id,
      );
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.savedWordToFolder(term.termWord, folder.name),
      );
    } on Object catch (e) {
      if (!mounted) return;
      final rawError = e.toString().replaceAll('Exception: ', '');
      showAppSnackBar(
        context,
        context.l10n.couldNotSaveToFolder(folder.name, rawError),
        isError: true,
      );
    }
  }

  bool _matches(TermEntity t) =>
      t.termWord.toLowerCase().contains(_query) ||
      t.definitions.any((d) => d.toLowerCase().contains(_query));

  String? _pairKeyFor(TermEntity term) {
    final rawSrc = term.sourceLanguage?.trim();
    final rawTgt = term.targetLanguage?.trim();
    if (rawSrc == null || rawSrc.isEmpty || rawTgt == null || rawTgt.isEmpty) {
      return null;
    }
    final src =
        TranslationLanguage.tryParse(rawSrc)?.backendValue ??
        rawSrc.toUpperCase();
    final tgt =
        TranslationLanguage.tryParse(rawTgt)?.backendValue ??
        rawTgt.toUpperCase();
    return '$src->$tgt';
  }

  List<_LanguagePairGroup> _extractLanguagePairs(List<TermEntity> terms) {
    final counts = <String, _LanguagePairGroup>{};
    for (final term in terms) {
      final key = _pairKeyFor(term);
      if (key == null) continue;
      final existing = counts[key];
      if (existing != null) {
        counts[key] = existing.copyWith(count: existing.count + 1);
      } else {
        counts[key] = _LanguagePairGroup(
          key: key,
          sourceLanguage: term.sourceLanguage!,
          targetLanguage: term.targetLanguage!,
          count: 1,
        );
      }
    }
    final pairs = counts.values.toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    return pairs;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          ),
          backgroundColor: Colors.transparent,
          centerTitle: false,
          title: Text(
            l10n.syncedVocabulary,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Material(
                color: panelFill(context),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    tooltip: l10n.syncWithCloud,
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.sync_rounded, size: 20),
                    onPressed: () => context
                        .read<VocabularyCubit>()
                        .getAllTerms(force: true),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.isTablet ? 800 : double.infinity,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.search,
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: panelFill(context),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: panelBorder(context)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: panelBorder(context)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(
                          color: scheme.primary.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.clear,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: _clearSearch,
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: BlocConsumer<VocabularyCubit, VocabularyState>(
                    listenWhen: (prev, current) =>
                        current is VocabularyFailure ||
                        (current is VocabularyLoaded &&
                            current.message != null &&
                            current.message!.isNotEmpty &&
                            current.message != prev.message),
                    listener: (context, state) {
                      final message = state is VocabularyFailure
                          ? state.message
                          : (state is VocabularyLoaded ? state.message : null);
                      if (message != null && message.isNotEmpty) {
                        showAppSnackBar(
                          context,
                          context.localizeErrorMessage(message),
                          isError: true,
                        );
                      }
                    },
                    buildWhen: (prev, current) =>
                        !(current is VocabularyLoading &&
                            prev is VocabularyLoaded),
                    builder: (context, state) {
                      final isLoading =
                          (state is VocabularyLoading ||
                              state is VocabularyInitial ||
                              (state is VocabularyLoaded && state.isLoading)) &&
                          context.read<VocabularyCubit>().syncedTerms.isEmpty;
                      final all = state is VocabularyLoaded
                          ? context.read<VocabularyCubit>().syncedTerms
                          : <TermEntity>[];

                      final pairs = _extractLanguagePairs(all);
                      final activePairKey =
                          _selectedPairKey != null &&
                              pairs.any((p) => p.key == _selectedPairKey)
                          ? _selectedPairKey
                          : null;

                      final pairFiltered = activePairKey == null
                          ? all
                          : all
                                .where((t) => _pairKeyFor(t) == activePairKey)
                                .toList();

                      final terms = _query.isEmpty
                          ? pairFiltered
                          : pairFiltered.where(_matches).toList();
                      final sortedTerms = _sortOption.sort(terms);

                      return Column(
                        children: [
                          if (!isLoading && pairs.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            _LanguagePairFilterBar(
                              totalCount: all.length,
                              pairs: pairs,
                              selectedPairKey: activePairKey,
                              onSelected: (key) {
                                setState(() => _selectedPairKey = key);
                              },
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 16, 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: scheme.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.cloudSynced,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  l10n.termCount(
                                    isLoading ? 0 : sortedTerms.length,
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TermSortFormatButton(
                                  sortOption: _sortOption,
                                  formatMode: _formatMode,
                                  onSortChanged: (s) =>
                                      setState(() => _sortOption = s),
                                  onFormatChanged: (f) =>
                                      setState(() => _formatMode = f),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                if (isLoading) {
                                  return Skeletonizer(
                                    effect: ShimmerEffect(
                                      baseColor: isDark
                                          ? Colors.white.withValues(alpha: 0.15)
                                          : scheme.surfaceContainerHighest
                                                .withValues(alpha: 0.5),
                                      highlightColor: isDark
                                          ? Colors.white.withValues(alpha: 0.35)
                                          : scheme.surfaceBright,
                                    ),
                                    child: _buildList(
                                      TermTile.placeholders,
                                      skeleton: true,
                                    ),
                                  );
                                }
                                if (all.isEmpty) {
                                  return EmptyMessage(
                                    icon: Icons.cloud_off_rounded,
                                    title: l10n.noSyncedTerms,
                                    subtitle: l10n.noSyncedTermsSubtitle,
                                    actionLabel: l10n.refresh,
                                    onAction: () => context
                                        .read<VocabularyCubit>()
                                        .getAllTerms(force: true),
                                  );
                                }
                                if (sortedTerms.isEmpty) {
                                  return EmptyMessage(
                                    icon: Icons.search_off_rounded,
                                    title: l10n.noResults,
                                    subtitle: l10n.noResultsSubtitle(_query),
                                  );
                                }
                                return RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: _buildList(sortedTerms),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(List<TermEntity> terms, {bool skeleton = false}) {
    final l10n = context.l10n;

    return ListView.separated(
      physics: skeleton
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: terms.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final term = terms[index];
        return TermTile(
          key: ValueKey(
            '${term.id}|${term.termWord}|${term.sourceLanguage}|${term.targetLanguage}',
          ),
          term: term,
          isOriginalFormat: _formatMode.isOriginal,
          onTap: () => VocabularyDetail.show(context, term),
          onDelete: () {
            unawaited(context.read<VocabularyCubit>().deleteTermById(term.id));
          },
          trailing: Material(
            color: panelFill(context),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 44,
              height: 44,
              child: IconButton(
                tooltip: l10n.saveToFolder,
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                onPressed: () => _saveToFolder(term),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LanguagePairGroup {
  const new({
    required this.key,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.count,
  });

  final String key;
  final String sourceLanguage;
  final String targetLanguage;
  final int count;

  _LanguagePairGroup copyWith({int? count}) => _LanguagePairGroup(
    key: key,
    sourceLanguage: sourceLanguage,
    targetLanguage: targetLanguage,
    count: count ?? this.count,
  );
}

class _LanguagePairFilterBar extends StatelessWidget {
  const new({
    required this.totalCount,
    required this.pairs,
    required this.selectedPairKey,
    required this.onSelected,
  });

  final int totalCount;
  final List<_LanguagePairGroup> pairs;
  final String? selectedPairKey;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: pairs.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _FilterChipPill(
              label: l10n.filterAll,
              count: totalCount,
              selected: selectedPairKey == null,
              onTap: () => onSelected(null),
            );
          }
          final pair = pairs[index - 1];
          final srcLabel = context.localizedLanguageLabel(pair.sourceLanguage);
          final tgtLabel = context.localizedLanguageLabel(pair.targetLanguage);
          final isSelected = selectedPairKey == pair.key;
          return _FilterChipPill(
            label: '$srcLabel → $tgtLabel',
            count: pair.count,
            selected: isSelected,
            onTap: () => onSelected(isSelected ? null : pair.key),
          );
        },
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const new({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    final countFg = selected
        ? scheme.onPrimary.withValues(alpha: 0.85)
        : scheme.onSurfaceVariant;

    return Material(
      color: selected ? scheme.primary : panelFill(context),
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(color: panelBorder(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: fg,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: countFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
