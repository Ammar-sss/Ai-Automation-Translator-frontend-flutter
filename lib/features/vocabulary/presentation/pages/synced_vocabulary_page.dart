import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/vocabulary_detail.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/empty_message.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_picker_sheet.dart';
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
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context.read<VocabularyCubit>().getAllTerms();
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
    cubit.getAllTerms(force: true);
    await done.timeout(
      const Duration(seconds: 8),
      onTimeout: () => cubit.state,
    );
  }

  Future<void> _saveToFolder(Term term) async {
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
    } catch (e) {
      if (!mounted) return;
      final rawError = e.toString().replaceAll('Exception: ', '');
      showAppSnackBar(
        context,
        context.l10n.couldNotSaveToFolder(folder.name, rawError),
        isError: true,
      );
    }
  }

  bool _matches(Term t) =>
      t.termWord.toLowerCase().contains(_query) ||
      t.termDefinitions.any((d) => d.definition.toLowerCase().contains(_query));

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
                BlocBuilder<VocabularyCubit, VocabularyState>(
                  builder: (context, state) {
                    final termsCount = state is VocabularyLoaded
                        ? context.read<VocabularyCubit>().syncedTerms.length
                        : 0;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 6,
                      ),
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
                            l10n.termCount(termsCount),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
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
                          state is VocabularyLoading ||
                          state is VocabularyInitial ||
                          (state is VocabularyLoaded && state.isLoading);
                      final all = state is VocabularyLoaded
                          ? context.read<VocabularyCubit>().syncedTerms
                          : <Term>[];

                      if (isLoading) {
                        final scheme = Theme.of(context).colorScheme;
                        final isDark = scheme.brightness == Brightness.dark;
                        return Skeletonizer(
                          effect: ShimmerEffect(
                            baseColor: isDark
                                ? Colors.white.withValues(alpha: 0.15)
                                : scheme.surfaceContainerHighest.withValues(
                                    alpha: 0.5,
                                  ),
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

                      final terms = _query.isEmpty
                          ? all
                          : all.where(_matches).toList();
                      if (terms.isEmpty) {
                        return EmptyMessage(
                          icon: Icons.search_off_rounded,
                          title: l10n.noResults,
                          subtitle: l10n.noResultsSubtitle(_query),
                        );
                      }
                      return RefreshIndicator(
                        onRefresh: _refresh,
                        child: _buildList(terms),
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

  Widget _buildList(List<Term> terms, {bool skeleton = false}) {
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
          term: term,
          onTap: () => VocabularyDetail.show(context, term),
          onDelete: () {
            context.read<VocabularyCubit>().deleteTermById(term.id);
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
