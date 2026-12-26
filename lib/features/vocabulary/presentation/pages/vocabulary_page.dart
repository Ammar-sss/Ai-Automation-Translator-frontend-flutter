import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/empty_message.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_grid.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_input_dialog.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/vocabulary_header.dart';

class VocabularyPage extends StatelessWidget {
  const new({super.key});

  void _practiceFolder(BuildContext context, FolderEntity folder) {
    unawaited(
      context.push(AppRoutes.practice, extra: folder).then<void>((_) async {
        if (context.mounted) await context.read<FolderCubit>().loadFolders();
      }),
    );
  }

  Future<void> _showCreateFolderDialog(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => FolderInputDialog(
        title: context.l10n.newFolder,
        actionLabel: context.l10n.create,
      ),
    );
    if (name != null && context.mounted) {
      await context.read<FolderCubit>().createFolder(name);
    }
  }

  Future<void> _showRenameFolderDialog(
    BuildContext context,
    FolderEntity folder,
  ) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => FolderInputDialog(
        title: context.l10n.renameFolder,
        initialValue: folder.name,
        actionLabel: context.l10n.rename,
      ),
    );
    if (newName != null && context.mounted) {
      await context.read<FolderCubit>().renameFolder(folder.id, newName);
    }
  }

  Future<void> _confirmDeleteFolder(
    BuildContext context,
    FolderEntity folder,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = ctx.l10n;
        return AlertDialog(
          title: Text(l10n.deleteFolderTitle),
          content: Text(l10n.deleteFolderMessage(folder.name)),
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
    if (confirmed == true && context.mounted) {
      await context.read<FolderCubit>().deleteFolder(folder.id);
    }
  }

  void _openFolder(BuildContext context, FolderEntity folder) {
    // FolderTermsPage loads its own terms in initState.
    unawaited(
      context.push(AppRoutes.folderTerms, extra: folder).then<void>((_) async {
        if (context.mounted) await context.read<FolderCubit>().loadFolders();
      }),
    );
  }

  /// Completes when the reload finishes so the pull-to-refresh spinner
  /// stays visible for the right amount of time.
  Future<void> _refresh(BuildContext context) async {
    final cubit = context.read<FolderCubit>();
    final done = cubit.stream.firstWhere(
      (s) => s is FoldersLoaded || s is FolderFailure,
    );
    unawaited(cubit.loadFolders());
    await done.timeout(
      const Duration(seconds: 5),
      onTimeout: () => cubit.state,
    );
  }

  List<Widget> _slivers(BuildContext context, FolderState state) {
    final l10n = context.l10n;
    return switch (state) {
      FoldersLoaded(:final folders) when folders.isEmpty => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyMessage(
            icon: Icons.folder_outlined,
            title: l10n.noFoldersYet,
            subtitle: l10n.noFoldersYetSubtitle,
            actionLabel: l10n.createFolder,
            onAction: () => _showCreateFolderDialog(context),
          ),
        ),
      ],
      FoldersLoaded(:final folders) => [
        SliverToBoxAdapter(
          child: VocabularyHeader(
            folderCount: folders.length,
            totalTermsCount: folders.fold<int>(0, (s, i) => s + i.termCount),
          ),
        ),
        FolderGrid(
          folders: folders,
          onTap: (f) => _openFolder(context, f),
          onPractice: (f) => _practiceFolder(context, f),
          onRename: (f) => _showRenameFolderDialog(context, f),
          onDelete: (f) => _confirmDeleteFolder(context, f),
        ),
      ],
      FolderLoading() => const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      FolderFailure(:final message) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyMessage(
            icon: Icons.error_outline_rounded,
            title: l10n.somethingWentWrong,
            subtitle: context.localizeErrorMessage(message ?? l10n.error),
            actionLabel: l10n.tryAgain,
            onAction: () => context.read<FolderCubit>().loadFolders(),
          ),
        ),
      ],
      _ => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyMessage(
            icon: Icons.folder_outlined,
            title: l10n.yourVocabularyFolders,
            subtitle: l10n.yourVocabularyFoldersSubtitle,
            actionLabel: l10n.loadFolders,
            onAction: () => context.read<FolderCubit>().loadFolders(),
          ),
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet ? 850 : double.infinity,
          ),
          child: BlocBuilder<FolderCubit, FolderState>(
            // Refreshing keeps the current list on screen instead of
            // flashing a spinner.
            buildWhen: (prev, current) {
              if (current is FolderLoading && prev is FoldersLoaded) {
                return false;
              }
              return current is FolderLoading ||
                  current is FoldersLoaded ||
                  current is FolderFailure ||
                  current is FolderInitial;
            },
            builder: (context, state) => RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: _slivers(context, state),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 88),
        child: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _showCreateFolderDialog(context),
          icon: const Icon(Icons.create_new_folder_outlined),
          label: Text(context.l10n.newFolder),
        ),
      ),
    );
  }
}
