import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/empty_message.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_input_dialog.dart';

/// Bottom sheet to choose which folder a term is saved into.
class FolderPickerSheet extends StatefulWidget {
  const new({
    super.key,
    required this.termWord,
    this.sourceLanguage,
    this.targetLanguage,
  });

  final String termWord;
  final String? sourceLanguage;
  final String? targetLanguage;

  /// Returns the selected [FolderEntity], or null if dismissed.
  static Future<FolderEntity?> show(
    BuildContext context, {
    required String termWord,
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    return showModalBottomSheet<FolderEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FolderPickerSheet(
        termWord: termWord,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      ),
    );
  }

  @override
  State<FolderPickerSheet> createState() => _FolderPickerSheetState();
}

class _FolderPickerSheetState extends State<FolderPickerSheet> {
  Set<int> _containing = const {};

  @override
  void initState() {
    super.initState();
    unawaited(context.read<FolderCubit>().loadFolders());
    unawaited(_checkExistingLinks());
  }

  Future<void> _checkExistingLinks() async {
    try {
      final ids = await context.read<FolderCubit>().getFolderIdsForTerm(
        widget.termWord,
        sourceLanguage: widget.sourceLanguage,
        targetLanguage: widget.targetLanguage,
      );
      if (mounted) setState(() => _containing = ids.toSet());
    } on Object catch (e, st) {
      AppLogger.warning('FolderPickerSheet._checkExistingLinks failed', e, st);
    }
  }

  Future<void> _createFolder() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => FolderInputDialog(
        title: context.l10n.newFolder,
        actionLabel: context.l10n.create,
      ),
    );
    if (name == null || !mounted) return;

    final folderCubit = context.read<FolderCubit>();
    final newId = await folderCubit.createFolder(name);
    if (newId == null) return;
    final created = await folderCubit.getFolderById(newId);
    if (!mounted || created == null) return;
    Navigator.pop(context, created);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.saveToFolder,
                        style: text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '\u201C${widget.termWord}\u201D',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.newFolder,
                  onPressed: _createFolder,
                  icon: const Icon(Icons.create_new_folder_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(
              child: BlocBuilder<FolderCubit, FolderState>(
                builder: (context, state) {
                  final folders = state is FoldersLoaded
                      ? state.folders
                      : const <FolderInfo>[];

                  if (folders.isEmpty) {
                    if (state is FolderLoading || state is FolderInitial) {
                      return const SizedBox(
                        height: 160,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return SizedBox(
                      height: 260,
                      child: EmptyMessage(
                        icon: Icons.folder_open_rounded,
                        title: l10n.noFoldersYet,
                        subtitle: l10n.createFolderToStoreWord,
                        actionLabel: l10n.createFolder,
                        onAction: _createFolder,
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: folders.length,
                    itemBuilder: (context, index) {
                      final item = folders[index];
                      final saved = _containing.contains(item.folder.id);

                      return ListTile(
                        enabled: !saved,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        leading: Icon(
                          Icons.folder_rounded,
                          color: saved
                              ? scheme.onSurfaceVariant.withValues(alpha: 0.5)
                              : scheme.secondary,
                        ),
                        title: Text(item.folder.name),
                        subtitle: Text(
                          saved
                              ? l10n.alreadySavedHere
                              : l10n.termCount(item.termCount),
                        ),
                        trailing: saved
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: scheme.primary,
                              )
                            : null,
                        onTap: saved
                            ? null
                            : () => Navigator.pop(context, item.folder),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
