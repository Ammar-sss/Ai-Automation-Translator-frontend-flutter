import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/features/practice/presentation/models/practice_models.dart';
import 'package:smart_translator_test/features/practice/presentation/pages/flashcard_session_screen.dart';

import 'localized_test_app.dart';

const _englishCard = Flashcard(
  term: 'apple',
  meaning: 'fruit',
  translations: ['une pomme'],
  example: 'An apple a day.',
  highlight: 'apple',
  exampleTranslation: 'Une pomme par jour.',
);

const _arabicCard = Flashcard(
  term: 'apple',
  meaning: 'fruit',
  translations: ['تفاحة'],
  example: 'An apple a day.',
  highlight: 'apple',
  exampleTranslation: 'تفاحة كل يوم.',
);

Future<void> _showCardBack(WidgetTester tester, Flashcard card) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    LocalizedTestApp(home: FlashcardSessionScreen(cards: [card])),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('apple'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('translation and example align left for LTR text', (
    tester,
  ) async {
    await _showCardBack(tester, _englishCard);

    for (final text in ['une pomme', 'Une pomme par jour.']) {
      final rendered = tester.widget<Text>(find.text(text));
      expect(rendered.textDirection, TextDirection.ltr);
      expect(rendered.textAlign, TextAlign.left);
    }
  });

  testWidgets('translation and example align right for RTL text', (
    tester,
  ) async {
    await _showCardBack(tester, _arabicCard);

    for (final text in ['تفاحة', 'تفاحة كل يوم.']) {
      final rendered = tester.widget<Text>(find.text(text));
      expect(rendered.textDirection, TextDirection.rtl);
      expect(rendered.textAlign, TextAlign.right);
    }
  });

  testWidgets('session result receives the calculated streak', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    SessionResult? result;

    await tester.pumpWidget(
      LocalizedTestApp(
        home: FlashcardSessionScreen(
          cards: const [_englishCard],
          onSessionCompleted: () async => 4,
          onFinished: (value) => result = value,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();

    expect(result?.streakDays, 4);
    expect(result?.streakBonus, 20);
  });
}
