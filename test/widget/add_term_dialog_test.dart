import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/add_term_dialog.dart';

import 'localized_test_app.dart';

void main() {
  testWidgets('shows localized add-term labels in English', (tester) async {
    await _openDialog(tester, const Locale('en'));

    expect(find.text('Source Language (Term)'), findsOneWidget);
    expect(find.text('Definitions'), findsOneWidget);
    expect(find.text('Add definition'), findsOneWidget);

    await tester.ensureVisible(find.text('Add definition'));
    await tester.tap(find.text('Add definition'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove definition'), findsNWidgets(2));
  });

  testWidgets('shows localized add-term labels in Arabic', (tester) async {
    await _openDialog(tester, const Locale('ar'));

    expect(find.text('لغة المصدر (الكلمة)'), findsOneWidget);
    expect(find.text('التعريفات'), findsOneWidget);
    expect(find.text('إضافة تعريف'), findsOneWidget);

    await tester.ensureVisible(find.text('إضافة تعريف'));
    await tester.tap(find.text('إضافة تعريف'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إزالة التعريف'), findsNWidgets(2));
  });
}

Future<void> _openDialog(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () {
              unawaited(AddTermDialog.show(context, folderName: 'Words'));
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}
