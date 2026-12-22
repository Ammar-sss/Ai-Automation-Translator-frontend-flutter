import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';

class ProfileHeader extends StatelessWidget {
  const new({
    super.key,
    required this.username,
    required this.email,
    required this.isEnabled,
    required this.onEdit,
  });

  final String username;
  final String email;
  final bool isEnabled;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final statusColor = isEnabled ? scheme.secondary : scheme.tertiary;

    return Column(
      children: [
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: Container(
            width: 108,
            height: 108,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: heroGradient,
              border: Border.all(color: panelBorder(context), width: 4),
              boxShadow: [
                BoxShadow(
                  color: heroEnd.withValues(alpha: 0.4),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          username,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        if (email.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            email,
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isEnabled
                    ? Icons.check_circle_rounded
                    : Icons.warning_amber_rounded,
                size: 16,
                color: statusColor,
              ),
              const SizedBox(width: 6),
              Text(
                isEnabled ? l10n.activeAccount : l10n.deactivatedAccount,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.tonalIcon(
          onPressed: onEdit,
          style: FilledButton.styleFrom(
            backgroundColor: panelFill(context),
            foregroundColor: scheme.primary,
            side: BorderSide(color: panelBorder(context)),
            minimumSize: const Size(0, 48),
          ),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: Text(l10n.editProfile),
        ),
      ],
    );
  }
}
