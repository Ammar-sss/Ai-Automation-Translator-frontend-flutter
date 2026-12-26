import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';

enum TermSortOption {
  original,
  alphabetical,
  reverseAlphabetical,
  newest,
  oldest;

  List<TermEntity> sort(List<TermEntity> terms) {
    if (terms.length <= 1) return terms;
    final copy = List<TermEntity>.from(terms);
    switch (this) {
      case TermSortOption.original:
        return copy;
      case TermSortOption.alphabetical:
        return copy..sort(
          (a, b) =>
              a.termWord.toLowerCase().compareTo(b.termWord.toLowerCase()),
        );
      case TermSortOption.reverseAlphabetical:
        return copy..sort(
          (a, b) =>
              b.termWord.toLowerCase().compareTo(a.termWord.toLowerCase()),
        );
      case TermSortOption.newest:
        return copy..sort((a, b) => b.id.compareTo(a.id));
      case TermSortOption.oldest:
        return copy..sort((a, b) => a.id.compareTo(b.id));
    }
  }

  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      TermSortOption.original => l10n.sortOriginal,
      TermSortOption.alphabetical => l10n.sortAlphabetical,
      TermSortOption.reverseAlphabetical => l10n.sortReverseAlphabetical,
      TermSortOption.newest => l10n.sortNewest,
      TermSortOption.oldest => l10n.sortOldest,
    };
  }
}

enum TermFormatMode {
  original,
  compact;

  bool get isOriginal => this == TermFormatMode.original;

  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      TermFormatMode.original => l10n.originalFormat,
      TermFormatMode.compact => l10n.compactFormat,
    };
  }
}

/// Compact button trigger and selection sheet for Sort & Format options.
class TermSortFormatButton extends StatelessWidget {
  const new({
    super.key,
    required this.sortOption,
    required this.formatMode,
    required this.onSortChanged,
    required this.onFormatChanged,
  });

  final TermSortOption sortOption;
  final TermFormatMode formatMode;
  final ValueChanged<TermSortOption> onSortChanged;
  final ValueChanged<TermFormatMode> onFormatChanged;

  bool get _isDefault =>
      sortOption == TermSortOption.original &&
      formatMode == TermFormatMode.original;

  void _showSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _TermSortFormatSheet(
        sortOption: sortOption,
        formatMode: formatMode,
        onSortChanged: (s) {
          onSortChanged(s);
          Navigator.pop(ctx);
        },
        onFormatChanged: (f) {
          onFormatChanged(f);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: _isDefault
          ? panelFill(context)
          : scheme.primaryContainer.withValues(alpha: 0.6),
      shape: StadiumBorder(
        side: BorderSide(
          color: _isDefault ? panelBorder(context) : scheme.primary,
          width: _isDefault ? 1 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.tune_rounded,
                size: 15,
                color: _isDefault ? scheme.onSurfaceVariant : scheme.primary,
              ),
              const SizedBox(width: 4),
              Text(
                context.l10n.sort,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _isDefault ? scheme.onSurfaceVariant : scheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermSortFormatSheet extends StatelessWidget {
  const new({
    required this.sortOption,
    required this.formatMode,
    required this.onSortChanged,
    required this.onFormatChanged,
  });

  final TermSortOption sortOption;
  final TermFormatMode formatMode;
  final ValueChanged<TermSortOption> onSortChanged;
  final ValueChanged<TermFormatMode> onFormatChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.sortAndFormat,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.sortBy,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TermSortOption.values.map((opt) {
              final selected = opt == sortOption;
              return ChoiceChip(
                label: Text(opt.label(context)),
                selected: selected,
                onSelected: (_) => onSortChanged(opt),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.displayFormat,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TermFormatMode.values.map((mode) {
              final selected = mode == formatMode;
              return ChoiceChip(
                label: Text(mode.label(context)),
                selected: selected,
                onSelected: (_) => onFormatChanged(mode),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
