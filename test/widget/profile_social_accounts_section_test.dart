import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/widgets/setting_tile.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/profile_social_accounts_section.dart';

import 'localized_test_app.dart';

void main() {
  testWidgets(
    'unlinked Google can be linked but email status is not actionable',
    (tester) async {
      var googleLinkCalls = 0;
      const user = UserEntity(
        id: 1,
        username: 'tester',
        email: 'tester@example.com',
        enabled: true,
      );

      await tester.pumpWidget(
        LocalizedTestApp(
          home: ProfileSocialAccountsSection(
            user: user,
            onLinkGoogle: () => googleLinkCalls++,
          ),
        ),
      );

      final tiles = tester
          .widgetList<SettingTile>(find.byType(SettingTile))
          .toList();
      expect(tiles, hasLength(2));
      expect(tiles[0].onTap, isNotNull);
      expect(tiles[1].onTap, isNull);
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

      tiles[0].onTap!();
      expect(googleLinkCalls, 1);
    },
  );

  testWidgets(
    'linked Google and verified email show green checks and cannot relink',
    (tester) async {
      var googleLinkCalls = 0;
      const user = UserEntity(
        id: 1,
        username: 'tester',
        email: 'tester@example.com',
        enabled: true,
        emailVerified: true,
        linkedProviders: ['google'],
      );

      await tester.pumpWidget(
        LocalizedTestApp(
          home: ProfileSocialAccountsSection(
            user: user,
            onLinkGoogle: () => googleLinkCalls++,
          ),
        ),
      );

      final tiles = tester
          .widgetList<SettingTile>(find.byType(SettingTile))
          .toList();
      expect(tiles, hasLength(2));
      expect(tiles[0].onTap, isNull);
      expect(tiles[1].onTap, isNull);
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
      expect(
        tester
            .widget<Icon>(find.byIcon(Icons.check_circle_rounded).first)
            .color,
        Colors.green,
      );

      expect(googleLinkCalls, 0);
    },
  );
}
