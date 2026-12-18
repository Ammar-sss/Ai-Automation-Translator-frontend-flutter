import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

/// Small summary line under the large "Vocabulary" title.
/// (The title itself is now a SliverAppBar.large in the page.)
class VocabularyHeader extends StatelessWidget {
  const new({
    super.key,
    required this.folderCount,
    required this.totalTermsCount,
  });

  final int? folderCount;
  final int? totalTermsCount;

  @override
  Widget build(BuildContext context) {
    if (folderCount == null || totalTermsCount == null) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    final folders = context.l10n.folderCount(folderCount!);
    final words = context.l10n.wordCount(totalTermsCount!);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Text(
        '$folders · $words',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
