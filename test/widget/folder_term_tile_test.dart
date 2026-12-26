import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_terms_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/widgets/folder_term_tile.dart';

import 'localized_test_app.dart';

class MockFolderTermsCubit extends MockCubit<FolderTermsState>
    implements FolderTermsCubit;

class MockVocabularyCubit extends MockCubit<VocabularyState>
    implements VocabularyCubit;

void main() {
  setUpAll(() {
    registerFallbackValue(
      const TermEntity(
        id: 0,
        termWord: '',
        definitions: {},
        examples: {},
        exampleDefinitions: {},
      ),
    );
  });

  testWidgets(
    'FolderTermTile delete removes only from current folder and never calls deleteLocalTerm',
    (tester) async {
      final mockFolderTermsCubit = MockFolderTermsCubit();
      final mockVocabularyCubit = MockVocabularyCubit();

      when(() => mockFolderTermsCubit.state)
          .thenReturn(const FolderTermsLoaded(folderId: 7, terms: []));
      when(() => mockVocabularyCubit.state)
          .thenReturn(const VocabularyLoaded(terms: []));
      when(
        () => mockVocabularyCubit.isTermSavedOnline(
          any(),
          sourceLanguage: any(named: 'sourceLanguage'),
          targetLanguage: any(named: 'targetLanguage'),
        ),
      ).thenReturn(false);
      when(
        () => mockVocabularyCubit.getSavedOnlineTerm(
          any(),
          sourceLanguage: any(named: 'sourceLanguage'),
          targetLanguage: any(named: 'targetLanguage'),
        ),
      ).thenReturn(null);
      when(() => mockVocabularyCubit.onlineStatusLoaded).thenReturn(false);
      when(
        () => mockFolderTermsCubit.removeTermFromFolder(
          termId: any(named: 'termId'),
          folderId: any(named: 'folderId'),
          termWord: any(named: 'termWord'),
          sourceLanguage: any(named: 'sourceLanguage'),
          targetLanguage: any(named: 'targetLanguage'),
        ),
      ).thenAnswer((_) async {});
      when(() => mockVocabularyCubit.deleteLocalTerm(any()))
          .thenAnswer((_) async {});

      const term = TermEntity(
        id: 42,
        termWord: 'serendipity',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        definitions: {'صدفة'},
        examples: {},
        exampleDefinitions: {},
      );

      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<FolderTermsCubit>.value(
                  value: mockFolderTermsCubit,
                ),
                BlocProvider<VocabularyCubit>.value(value: mockVocabularyCubit),
              ],
              child: const FolderTermTile(term: term, folderId: 7),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(FolderTermTile), const Offset(-300, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      verify(
        () => mockFolderTermsCubit.removeTermFromFolder(
          termId: 42,
          folderId: 7,
          termWord: 'serendipity',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
        ),
      ).called(1);
      verifyNever(() => mockVocabularyCubit.deleteLocalTerm(any()));
    },
  );
}
