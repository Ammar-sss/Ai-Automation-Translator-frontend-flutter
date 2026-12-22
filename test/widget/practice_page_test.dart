import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/features/practice/presentation/pages/practice_page.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

import 'localized_test_app.dart';

class MockElevenLabsService extends Mock implements ElevenLabsService;

void main() {
  group('PracticePage Widget Tests', () {
    testWidgets(
      'PracticePage renders flashcard deck and handles rating buttons',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final terms = [
          Term(
            id: 1,
            termWord: 'apple',
            sourceLanguage: 'en',
            targetLanguage: 'es',
            termDefinitions: {
              const TermDefinition(id: 1, definition: 'A red fruit'),
            },
            termExamples: {},
            exampleDefinitions: {},
          ),
        ];

        final mockTts = MockElevenLabsService();

        await tester.pumpWidget(
          LocalizedTestApp(
            home: MultiRepositoryProvider(
              providers: [
                RepositoryProvider<ElevenLabsService>.value(value: mockTts),
              ],
              child: PracticePage(initialTerms: terms),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify card front is visible
        expect(find.text('apple'), findsOneWidget);
        expect(find.text('1 / 1'), findsOneWidget);

        // Tap check icon ('Got It')
        await tester.tap(find.byIcon(Icons.check_rounded));
        await tester.pumpAndSettle();

        // Session summary mastered check
        expect(find.text('1'), findsWidgets);
        expect(find.text('Mastered'), findsOneWidget);
      },
    );
  });
}
