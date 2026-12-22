import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

import '../../../../core/util/responsive.dart';
import 'translate_style.dart';

class EmptyHint extends StatelessWidget {
  const new({super.key, this.onSelectPrompt});

  final ValueChanged<String>? onSelectPrompt;

  static const List<String> _samplePrompts = [
    'Serendipity',
    'Resilience',
    'Grateful',
    'Perseverance',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Icon(
                Icons.translate_rounded,
                size: context.sp(40, min: 36, max: 48),
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.aiTranslator,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.emptyHintSubtitle,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            if (onSelectPrompt != null) ...[
              const SizedBox(height: 24),
              Text(
                context.l10n.suggestions,
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final prompt in _samplePrompts)
                    ActionChip(
                      label: Text(prompt),
                      avatar: const Icon(Icons.north_west_rounded, size: 14),
                      labelStyle: text.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: panelFill(context),
                      side: BorderSide(color: panelBorder(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onPressed: () => onSelectPrompt!(prompt),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
