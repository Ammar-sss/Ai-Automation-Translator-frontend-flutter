import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart'
    as models;
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

void main() {
  late AppDatabase database;
  late VocabularyLocalDataSourceImpl localDataSource;

  setUp(() {
    database = AppDatabase(executor: NativeDatabase.memory());
    localDataSource = VocabularyLocalDataSourceImpl(db: database);
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'deletes by term identity, not a colliding cloud ID/local row ID',
    () async {
      final folderId = await database.createFolder('Test folder');

      await database.saveTermToFolder(
        term: models.Term(
          id: 0,
          termWord: 'unrelated',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {
            const TermDefinition(id: 0, definition: 'Keep this local term'),
          },
          termExamples: {Example(id: 0, exampleSentence: 'Keep')},
          exampleDefinitions: {
            ExampleDefinition(id: 0, exampleDefinition: 'Keep'),
          },
        ),
        folderId: folderId,
      );
      await database.saveTermToFolder(
        term: models.Term(
          id: 1,
          termWord: 'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {const TermDefinition(id: 0, definition: 'A fruit')},
          termExamples: {Example(id: 0, exampleSentence: 'An apple')},
          exampleDefinitions: {
            ExampleDefinition(id: 0, exampleDefinition: 'Fruit'),
          },
        ),
        folderId: folderId,
      );

      await localDataSource.deleteTerm(
        models.Term(
          id: 1,
          termWord: 'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {},
          termExamples: {},
          exampleDefinitions: {},
        ),
      );

      final remainingTerms = await database.getTermsByFolderId(folderId);
      expect(remainingTerms.map((term) => term.termWord), ['unrelated']);
    },
  );

  test(
    'removing a synced term from a folder deletes only its local row',
    () async {
      final folderId = await database.createFolder('Test folder');

      await database.saveTermToFolder(
        term: models.Term(
          id: 0,
          termWord: 'unrelated',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {},
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: folderId,
      );
      await database.saveTermToFolder(
        term: models.Term(
          id: 1,
          termWord: 'apple',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {},
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: folderId,
      );

      await database.removeTermFromFolder(
        termId: 1,
        folderId: folderId,
        termWord: 'apple',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
      );

      final remainingTerms = await database.getTermsByFolderId(folderId);
      expect(remainingTerms.map((term) => term.termWord), ['unrelated']);
    },
  );
}
