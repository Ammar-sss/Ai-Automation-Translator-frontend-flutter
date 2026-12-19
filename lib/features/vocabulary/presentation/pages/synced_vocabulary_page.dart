import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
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
    context.read<VocabularyCubit>().getAllTerms(force: true);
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

  Future<void> _confirmDelete(Term term) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = ctx.l10n;
        return AlertDialog(
          title: Text(l10n.deleteSyncedTermTitle),
          content: Text(l10n.deleteSyncedTermMessage(term.termWord)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      context.read<VocabularyCubit>().deleteTermById(term.id);
    }
  }

  bool _matches(Term t) =>
      t.termWord.toLowerCase().contains(_query) ||
      t.termDefinitions.any((d) => d.definition.toLowerCase().contains(_query));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.syncedVocabulary),
        actions: [
          IconButton(
            tooltip: l10n.syncWithCloud,
            icon: const Icon(Icons.sync_rounded),
            onPressed: () =>
                context.read<VocabularyCubit>().getAllTerms(force: true),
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
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const Icon(Icons.search_rounded),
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
                  // Pull-to-refresh keeps the list visible while reloading.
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
                      return Skeletonizer(
                        effect: ShimmerEffect(
                          baseColor: Colors.white.withValues(alpha: 0.15),
                          highlightColor: Colors.white.withValues(alpha: 0.35),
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
    );
  }

  Widget _buildList(List<Term> terms, {bool skeleton = false}) {
    final scheme = Theme.of(context).colorScheme;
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
        return Slidable(
          key: ValueKey('synced_${term.id}'),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            extentRatio: 0.3,
            children: [
              SlidableAction(
                onPressed: (_) => _confirmDelete(term),
                backgroundColor: scheme.errorContainer,
                foregroundColor: scheme.onErrorContainer,
                icon: Icons.delete_outline_rounded,
                label: l10n.delete,
                borderRadius: TermTile.radius,
              ),
            ],
          ),
          child: TermTile(
            term: term,
            showDeleteAction: false,
            onTap: () => VocabularyDetail.show(context, term),
            trailing: IconButton(
              tooltip: l10n.saveToFolder,
              icon: const Icon(Icons.bookmark_add_outlined),
              onPressed: () => _saveToFolder(term),
            ),
          ),
        );
      },
    );
  }
}
