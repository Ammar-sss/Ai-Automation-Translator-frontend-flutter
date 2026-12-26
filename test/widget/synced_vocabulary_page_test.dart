import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/pages/synced_vocabulary_page.dart';

import '../support/either_test_helpers.dart';
import 'localized_test_app.dart';

class _MockVocabularyRepository extends Mock implements VocabularyRepository;

void main() {
  late _MockVocabularyRepository repository;
  late VocabularyCubit cubit;

  final syncedTerms = <TermEntity>[
    const TermEntity(
      id: 1,
      termWord: 'استدامة',
      sourceLanguage: 'ARABIC',
      targetLanguage: 'ENGLISH',
      definitions: {'Sustainability'},
      examples: {},
      exampleDefinitions: {},
    ),
    const TermEntity(
      id: 2,
      termWord: 'Resilience',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'KURDISH_SORANI',
      definitions: {'خۆڕاگری'},
      examples: {},
      exampleDefinitions: {},
    ),
    const TermEntity(
      id: 3,
      termWord: 'Eloquent',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      definitions: {'بليغ'},
      examples: {},
      exampleDefinitions: {},
    ),
  ];

  setUp(() {
    repository = _MockVocabularyRepository();
    when(() => repository.getLocalTerms()).thenAnswer((_) async => right([]));
    when(() => repository.getAllTerms())
        .thenAnswer((_) async => right(syncedTerms));
    when(() => repository.updateLocalTerms(any()))
        .thenAnswer((_) async => rightUnit());
    cubit = VocabularyCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  testWidgets(
    'SyncedVocabularyPage displays language badges and filters by language pair',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: const LocalizedTestApp(home: SyncedVocabularyPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AR → EN'), findsOneWidget);
      expect(find.text('EN → KU'), findsOneWidget);
      expect(find.text('EN → AR'), findsOneWidget);

      expect(find.text('Arabic → English'), findsOneWidget);
      expect(find.text('English → Kurdish Sorani'), findsOneWidget);
      expect(find.text('3 terms'), findsOneWidget);

      // Filter by English -> Kurdish Sorani
      await tester.tap(find.text('English → Kurdish Sorani'));
      await tester.pumpAndSettle();

      expect(find.text('Resilience'), findsOneWidget);
      expect(find.text('استدامة'), findsNothing);
      expect(find.text('Eloquent'), findsNothing);
      expect(find.text('1 term'), findsOneWidget);

      // Tap All to restore
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('3 terms'), findsOneWidget);
    },
  );
}
