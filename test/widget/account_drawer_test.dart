import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/widgets/account_drawer.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

class MockUserRepository extends Mock implements UserRepository;

void main() {
  late UserCubit userCubit;

  setUp(() {
    userCubit = UserCubit(userRepository: MockUserRepository());
  });

  tearDown(() async {
    await userCubit.close();
  });

  testWidgets('account drawer follows the current RTL text direction', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider.value(
        value: userCubit,
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: AccountDrawer(
            onProfile: _noop,
            onSettings: _noop,
            onLogout: _noop,
            onVocabularySynced: _noop,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final drawerColumn = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Column),
    );

    expect(
      tester.renderObject<RenderFlex>(drawerColumn.first).textDirection,
      TextDirection.rtl,
    );
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
  });
}

void _noop() {}
