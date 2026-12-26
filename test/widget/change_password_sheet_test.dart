import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/change_password_sheet.dart';

import 'localized_test_app.dart';

class _MockUserRepository extends Mock implements UserRepository;

void main() {
  late UserCubit userCubit;

  setUp(() {
    userCubit = UserCubit(userRepository: _MockUserRepository());
  });

  tearDown(() async {
    await userCubit.close();
  });

  Widget buildPage(Locale locale) => LocalizedTestApp(
    locale: locale,
    home: BlocProvider.value(
      value: userCubit,
      child: const Scaffold(body: ChangePasswordSheet()),
    ),
  );

  testWidgets('localizes change-password labels and validation in Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(buildPage(const Locale('ar')));

    expect(find.text('تغيير كلمة المرور'), findsOneWidget);
    expect(find.text('كلمة المرور الحالية'), findsOneWidget);
    expect(find.text('كلمة المرور الجديدة'), findsOneWidget);
    expect(find.text('تأكيد كلمة المرور الجديدة'), findsOneWidget);
    expect(find.text('تحديث كلمة المرور'), findsOneWidget);

    await tester.tap(find.text('تحديث كلمة المرور'));
    await tester.pump();

    expect(find.text('يرجى إدخال كلمة المرور الحالية'), findsOneWidget);
    expect(find.text('يرجى إدخال كلمة مرور جديدة'), findsOneWidget);
    expect(find.text('يرجى تأكيد كلمة المرور الجديدة'), findsOneWidget);
  });

  testWidgets('localizes change-password labels in Spanish and French', (
    tester,
  ) async {
    await tester.pumpWidget(buildPage(const Locale('es')));
    expect(find.text('Cambiar contraseña'), findsOneWidget);
    expect(find.text('Contraseña actual'), findsOneWidget);
    expect(find.text('Nueva contraseña'), findsOneWidget);
    expect(find.text('Actualizar contraseña'), findsOneWidget);

    await tester.pumpWidget(buildPage(const Locale('fr')));
    expect(find.text('Modifier le mot de passe'), findsOneWidget);
    expect(find.text('Mot de passe actuel'), findsOneWidget);
    expect(find.text('Nouveau mot de passe'), findsOneWidget);
    expect(find.text('Mettre à jour le mot de passe'), findsOneWidget);
  });
}
