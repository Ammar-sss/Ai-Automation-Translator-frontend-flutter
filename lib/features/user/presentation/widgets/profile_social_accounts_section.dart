import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/widgets/setting_group.dart';
import 'package:smart_translator_test/core/widgets/setting_tile.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';

class ProfileSocialAccountsSection extends StatelessWidget {
  const new({super.key, required this.user, required this.onLinkGoogle});

  final UserEntity user;
  final VoidCallback onLinkGoogle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final googleLinked =
        user.googleLinked || user.linkedProviders.contains('google');

    return SettingsGroup(
      title: l10n.profileSocialAccounts,
      children: [
        SettingTile(
          icon: Icons.g_mobiledata,
          title: googleLinked
              ? l10n.profileGoogleLinked
              : l10n.profileLinkGoogle,
          subtitle: googleLinked
              ? l10n.profileGoogleLinkedSubtitle
              : l10n.profileLinkGoogleSubtitle,
          trailing: googleLinked
              ? const Icon(Icons.check_circle_rounded, color: Colors.green)
              : null,
          onTap: googleLinked ? null : onLinkGoogle,
        ),
        SettingTile(
          icon: Icons.email_outlined,
          title: l10n.email,
          subtitle: user.emailVerified
              ? l10n.profileEmailLinkedSubtitle
              : l10n.profileEmailUnverifiedSubtitle,
          trailing: user.emailVerified
              ? const Icon(Icons.check_circle_rounded, color: Colors.green)
              : null,
          onTap: null,
        ),
      ],
    );
  }
}
