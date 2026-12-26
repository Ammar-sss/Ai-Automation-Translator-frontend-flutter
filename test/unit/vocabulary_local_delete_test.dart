import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart'
    as models;
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

void main() {
  late AppDatabase database;
  late FolderDao folderDao;
  late VocabularyDao vocabularyDao;
  late VocabularyLocalDataSourceImpl localDataSource;

  setUp(() {
    database = AppDatabase(executor: NativeDatabase.memory());
    folderDao = FolderDao(database);
    vocabularyDao = VocabularyDao(database);
    localDataSource = VocabularyLocalDataSourceImpl(
      dao: VocabularyDao(database),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'deletes by term identity, not a colliding cloud ID/local row ID',
    () async {
      final folderId = await folderDao.createFolder('Test folder');

      await vocabularyDao.saveTermToFolder(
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
      await vocabularyDao.saveTermToFolder(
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

      final remainingTerms = await vocabularyDao.getTermsByFolderId(folderId);
      expect(remainingTerms.map((term) => term.termWord), ['unrelated']);
    },
  );

  test(
    'removing a synced term from a folder deletes only its local row',
    () async {
      final folderId = await folderDao.createFolder('Test folder');

      await vocabularyDao.saveTermToFolder(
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
      await vocabularyDao.saveTermToFolder(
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

      await vocabularyDao.removeTermFromFolder(
        termId: 1,
        folderId: folderId,
        termWord: 'apple',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
      );

      final remainingTerms = await vocabularyDao.getTermsByFolderId(folderId);
      expect(remainingTerms.map((term) => term.termWord), ['unrelated']);
    },
  );

  test(
    'removing a term from one folder preserves it in other folders',
    () async {
      final firstFolderId = await folderDao.createFolder('First');
      final secondFolderId = await folderDao.createFolder('Second');
      final sharedTerm = models.Term(
        id: 12,
        termWord: 'shared',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        termDefinitions: {
          const TermDefinition(id: 0, definition: 'Shared meaning'),
        },
        termExamples: {},
        exampleDefinitions: {},
      );

      await vocabularyDao.saveTermToFolder(
        term: sharedTerm,
        folderId: firstFolderId,
      );
      await vocabularyDao.saveTermToFolder(
        term: sharedTerm,
        folderId: secondFolderId,
      );

      await vocabularyDao.removeTermFromFolder(
        termId: sharedTerm.id,
        folderId: firstFolderId,
        termWord: sharedTerm.termWord,
        sourceLanguage: sharedTerm.sourceLanguage,
        targetLanguage: sharedTerm.targetLanguage,
      );

      expect(await vocabularyDao.getTermsByFolderId(firstFolderId), isEmpty);
      expect(
        (await vocabularyDao.getTermsByFolderId(secondFolderId))
            .single
            .termWord,
        'shared',
      );
      expect(await vocabularyDao.getTermsCount(), 1);
    },
  );

  test(
    'deletes the first matching local copy when a word has multiple copies',
    () async {
      final firstFolderId = await folderDao.createFolder('First');
      final secondFolderId = await folderDao.createFolder('Second');
      models.Term localTerm(String definition) => models.Term(
        id: 0,
        termWord: 'bank',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        termDefinitions: {TermDefinition(id: 0, definition: definition)},
        termExamples: {},
        exampleDefinitions: {},
      );

      await vocabularyDao.saveTermToFolder(
        term: localTerm('First meaning'),
        folderId: firstFolderId,
      );
      await vocabularyDao.saveTermToFolder(
        term: localTerm('Second meaning'),
        folderId: secondFolderId,
      );

      await localDataSource.deleteTerm(localTerm('First meaning'));

      expect(await vocabularyDao.getTermsCount(), 1);
      expect(
        (await vocabularyDao.getAllTerms())
            .single
            .termDefinitions
            .single
            .definition,
        'Second meaning',
      );
    },
  );
}
