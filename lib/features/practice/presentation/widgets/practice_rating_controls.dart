import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/recall_button.dart';

class PracticeRatingControls extends StatelessWidget {
  const new({
    super.key,
    required this.onAgain,
    required this.onHard,
    required this.onGotIt,
  });

  final VoidCallback onAgain;
  final VoidCallback onHard;
  final VoidCallback onGotIt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        RecallButton(
          icon: Icons.close_rounded,
          label: context.l10n.again,
          size: 64,
          iconColor: scheme.onErrorContainer,
          backgroundColor: scheme.errorContainer,
          onTap: onAgain,
        ),
        RecallButton(
          icon: Icons.check_rounded,
          label: context.l10n.gotIt,
          size: 64,
          iconColor: scheme.onPrimary,
          backgroundColor: scheme.primary,
          labelColor: scheme.primary,
          glow: true,
          onTap: onGotIt,
        ),
      ],
    );
  }
}
