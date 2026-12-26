import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';

class AccountDrawer extends StatelessWidget {
  const new({
    super.key,
    required this.onProfile,
    required this.onSettings,
    required this.onLogout,
    required this.onVocabularySynced,
  });

  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback onVocabularySynced;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Drawer(
      elevation: 0,
      backgroundColor: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          start: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocBuilder<UserCubit, UserState>(
              buildWhen: (previous, current) => previous != current,
              builder: (context, state) {
                final user = state is UserLoaded ? state.user : null;
                return InkWell(
                  onTap: onProfile,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                    child: Row(
                      children: [
                        const UserAvatar(radius: 28),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.username ?? l10n.userFallback,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.email ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          color: scheme.outline,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _DrawerItem(
              icon: Icons.person_outline_rounded,
              label: l10n.profile,
              onTap: onProfile,
            ),
            _DrawerItem(
              icon: Icons.cloud_done_outlined,
              label: l10n.syncedVocabulary,
              onTap: onVocabularySynced,
            ),
            _DrawerItem(
              icon: Icons.settings_outlined,
              label: l10n.settings,
              onTap: onSettings,
            ),
            const Spacer(),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _DrawerItem(
              icon: Icons.logout_rounded,
              label: l10n.logOut,
              color: scheme.error,
              onTap: onLogout,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  const new({super.key, required this.radius});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BlocBuilder<UserCubit, UserState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final username = state is UserLoaded ? state.user.username : '';
        return CircleAvatar(
          radius: radius,
          backgroundColor: scheme.primaryContainer,
          child: Text(
            username.isNotEmpty
                ? username[0].toUpperCase()
                : context.l10n.userFallback.substring(0, 1).toUpperCase(),
            style: TextStyle(
              fontSize: radius * 0.95,
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer,
            ),
          ),
        );
      },
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, color: color),
        title: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w500),
        ),
        onTap: onTap,
      ),
    );
  }
}
