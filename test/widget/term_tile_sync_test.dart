import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/term_tile.dart';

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

  final localTerm = Term(
    id: 0,
    termWord: 'hello',
    sourceLanguage: 'ENGLISH',
    targetLanguage: 'ARABIC',
    termDefinitions: {const TermDefinition(id: 0, definition: 'local meaning')},
    termExamples: {Example(id: 0, exampleSentence: 'Hello there')},
    exampleDefinitions: {
      ExampleDefinition(id: 0, exampleDefinition: 'Greeting'),
    },
  );

  setUp(() {
    repository = _MockVocabularyRepository();
    when(() => repository.getLocalTerms()).thenAnswer((_) async => []);
    when(() => repository.getAllTerms()).thenAnswer(
      (_) async => ApiResponse<List<TermEntity>>(
        data: [onlineTerm],
        message: 'Success',
        statusCode: 200,
      ),
    );
    when(() => repository.updateLocalTerms(any())).thenAnswer((_) async {});
    cubit = VocabularyCubit(repository);
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> pumpTile(
    WidgetTester tester, {
    int? folderId,
    Term? term,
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
        () => repository.findSyncedTerm(
          termWord: 'hello',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
        ),
      ).thenAnswer((_) async => onlineTerm);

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
    final newLocalTerm = Term(
      id: 0,
      termWord: 'goodbye',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      termDefinitions: {const TermDefinition(id: 0, definition: 'farewell')},
      termExamples: {},
      exampleDefinitions: {},
    );
    when(
      () => repository.findSyncedTerm(
        termWord: 'goodbye',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
      ),
    ).thenAnswer((_) async => null);
    when(
      () => repository.confirmTermSave(
        termWord: 'goodbye',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'farewell'},
        exampleSentence: '',
        exampleDefinition: '',
      ),
    ).thenAnswer(
      (_) async => ApiResponse<TermEntity>(
        data: newOnlineTerm,
        message: 'Saved',
        statusCode: 200,
      ),
    );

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
    verify(
      () => repository.confirmTermSave(
        termWord: 'goodbye',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'farewell'},
        exampleSentence: '',
        exampleDefinition: '',
      ),
    ).called(1);
    verifyNever(
      () => repository.updateSyncedTerm(
        id: any(named: 'id'),
        termWord: any(named: 'termWord'),
        sourceLanguage: any(named: 'sourceLanguage'),
        targetLanguage: any(named: 'targetLanguage'),
        definitions: any(named: 'definitions'),
        exampleSentence: any(named: 'exampleSentence'),
        exampleDefinition: any(named: 'exampleDefinition'),
      ),
    );
  });
}
