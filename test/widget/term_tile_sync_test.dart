import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_tile.dart';

import '../support/either_test_helpers.dart';
import 'localized_test_app.dart';

class _MockVocabularyRepository extends Mock implements VocabularyRepository;

class _FakeTermEntity extends Fake implements TermEntity;

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeTermEntity());
  });

  late _MockVocabularyRepository repository;
  late VocabularyCubit cubit;

  const onlineTerm = TermEntity(
    id: 41,
    termWord: 'hello',
    sourceLanguage: 'ENGLISH',
    targetLanguage: 'ARABIC',
    definitions: {'online meaning'},
    examples: {},
    exampleDefinitions: {},
  );

  const localTerm = TermEntity(
    id: 0,
    termWord: 'hello',
    sourceLanguage: 'ENGLISH',
    targetLanguage: 'ARABIC',
    definitions: {'local meaning'},
    examples: {'Hello there'},
    exampleDefinitions: {'Greeting'},
  );

  setUp(() {
    repository = _MockVocabularyRepository();
    when(() => repository.getLocalTerms()).thenAnswer((_) async => right([]));
    when(() => repository.getAllTerms())
        .thenAnswer((_) async => right([onlineTerm]));
    when(() => repository.updateLocalTerms(any()))
        .thenAnswer((_) async => rightUnit());
    when(() => repository.updateLocalTerm(any()))
        .thenAnswer((_) async => rightUnit());
    cubit = VocabularyCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> pumpTile(
    WidgetTester tester, {
    int? folderId,
    TermEntity? term,
    bool loadOnline = true,
  }) async {
    if (loadOnline) {
      await cubit.getAllTerms();
    }
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: LocalizedTestApp(
          home: Scaffold(
            body: TermTile(term: term ?? localTerm, folderId: folderId),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'syncing an existing online term automatically links and marks as synced',
    (tester) async {
      when(
        () => repository.confirmTermSave(
          termWord: 'hello',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          definitions: {'local meaning'},
          exampleSentence: 'Hello there',
          exampleDefinition: 'Greeting',
        ),
      ).thenAnswer((_) async => left('Conflict', statusCode: 409));
      when(
        () => repository.findSyncedTerm(
          termWord: 'hello',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
        ),
      ).thenAnswer((_) async => right(onlineTerm));

      await pumpTile(tester, loadOnline: false);

      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.cloud_upload_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(cubit.syncedTerms.single.id, onlineTerm.id);
    },
  );

  testWidgets('a new local term is posted without trying to update an ID', (
    tester,
  ) async {
    const newOnlineTerm = TermEntity(
      id: 42,
      termWord: 'goodbye',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      definitions: {'farewell'},
      examples: {},
      exampleDefinitions: {},
    );
    const newLocalTerm = TermEntity(
      id: 0,
      termWord: 'goodbye',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      definitions: {'farewell'},
      examples: {},
      exampleDefinitions: {},
    );
    when(
      () => repository.confirmTermSave(
        termWord: 'goodbye',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'farewell'},
        exampleSentence: '',
        exampleDefinition: '',
      ),
    ).thenAnswer((_) async => right(newOnlineTerm));

    await pumpTile(tester, term: newLocalTerm);
    await tester.tap(find.byIcon(Icons.cloud_upload_outlined));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(
      cubit.syncedTerms.any((term) => term.id == newOnlineTerm.id),
      isTrue,
    );
  });

  testWidgets('slidable keys distinguish local terms by language pair', (
    tester,
  ) async {
    const frenchTerm = TermEntity(
      id: 0,
      termWord: 'hello',
      sourceLanguage: 'FRENCH',
      targetLanguage: 'ENGLISH',
      definitions: {'bonjour'},
      examples: {},
      exampleDefinitions: {},
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: LocalizedTestApp(
          home: Scaffold(
            body: ListView(
              children: const [
                TermTile(term: localTerm, showDeleteAction: true),
                TermTile(term: frenchTerm, showDeleteAction: true),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('slidable_0_hello_ENGLISH_ARABIC')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('slidable_0_hello_FRENCH_ENGLISH')),
      findsOneWidget,
    );
  });
}
