import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

class FolderPopupMenu extends StatelessWidget {
  const new({
    required this.onRename,
    required this.onDelete,
    super.key,
    this.onPractice,
  });

  final VoidCallback? onPractice;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return PopupMenuButton<String>(
      tooltip: l10n.more,
      icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) {
        switch (value) {
          case 'practice':
            onPractice?.call();
          case 'rename':
            onRename();
          case 'delete':
            onDelete();
        }
      },
      itemBuilder: (_) => [
        if (onPractice != null)
          PopupMenuItem(
            value: 'practice',
            child: ListTile(
              leading: Icon(Icons.style_rounded, color: scheme.primary),
              title: Text(
                l10n.practiceDeck,
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              contentPadding: EdgeInsets.zero,
              dense: true,
            ),
          ),
        PopupMenuItem(
          value: 'rename',
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.rename),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: Icon(Icons.delete_outline_rounded, color: scheme.error),
            title: Text(l10n.delete, style: TextStyle(color: scheme.error)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
      ],
    );
  }
}
