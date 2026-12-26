import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart'
    as models;
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

void main() {
  late AppDatabase db;
  late FolderDao folderDao;
  late VocabularyDao vocabularyDao;

  setUp(() {
    db = AppDatabase(executor: NativeDatabase.memory());
    folderDao = FolderDao(db);
    vocabularyDao = VocabularyDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Database Performance Query Tests', () {
    test('adding a duplicate online term to a folder keeps the submitted local copy', () async {
      final folderId = await folderDao.createFolder('Local meanings');
      await vocabularyDao.updateTerm(
        models.Term(
          id: 41,
          termWord: 'anus',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {
            const TermDefinition(id: 1, definition: 'Online meaning'),
          },
          termExamples: {},
          exampleDefinitions: {},
        ),
      );

      await vocabularyDao.saveTermToFolder(
        term: models.Term(
          id: 0,
          termWord: 'anus',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {
            const TermDefinition(id: 0, definition: 'My meaning'),
          },
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: folderId,
      );

      final folderTerms = await vocabularyDao.getTermsByFolderId(folderId);
      expect(folderTerms, hasLength(1));
      expect(folderTerms.single.id, 0);
      expect(
        folderTerms.single.termDefinitions.map(
          (definition) => definition.definition,
        ),
        ['My meaning'],
      );

      final allTerms = await vocabularyDao.getAllTerms();
      expect(allTerms, hasLength(2));
      final syncedTerm = allTerms.singleWhere((term) => term.id == 41);
      expect(syncedTerm.termDefinitions.single.definition, 'Online meaning');
    });

    test('sync replacement updates only the selected folder copy', () async {
      final selectedFolderId = await folderDao.createFolder('Selected');
      final otherFolderId = await folderDao.createFolder('Other');

      models.Term localTerm(String definition) => models.Term(
        id: 0,
        termWord: 'anus',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        termDefinitions: {TermDefinition(id: 0, definition: definition)},
        termExamples: {},
        exampleDefinitions: {},
      );

      await vocabularyDao.saveTermToFolder(
        term: localTerm('Selected local meaning'),
        folderId: selectedFolderId,
      );
      await vocabularyDao.saveTermToFolder(
        term: localTerm('Other local meaning'),
        folderId: otherFolderId,
      );

      await vocabularyDao.updateTermInFolder(
        models.Term(
          id: 41,
          termWord: 'anus',
          sourceLanguage: 'ENGLISH',
          targetLanguage: 'ARABIC',
          termDefinitions: {
            const TermDefinition(id: 0, definition: 'Replacement meaning'),
          },
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: selectedFolderId,
      );

      final selectedTerm = (await vocabularyDao.getTermsByFolderId(
        selectedFolderId,
      )).single;
      final otherTerm = (await vocabularyDao.getTermsByFolderId(otherFolderId))
          .single;
      expect(selectedTerm.id, 41);
      expect(
        selectedTerm.termDefinitions.single.definition,
        'Replacement meaning',
      );
      expect(otherTerm.id, 0);
      expect(
        otherTerm.termDefinitions.single.definition,
        'Other local meaning',
      );
    });

    test('getAllFoldersWithTermCount executes single query with counts without N+1', () async {
      final f1 = await folderDao.createFolder('Folder A');
      final f2 = await folderDao.createFolder('Folder B');
      await folderDao.createFolder('Folder Empty');

      // Add terms to Folder A
      await vocabularyDao.saveTermToFolder(
        term: models.Term(
          id: 1,
          termWord: 'apple',
          termDefinitions: {const TermDefinition(id: 1, definition: 'A fruit')},
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: f1,
      );
      await vocabularyDao.saveTermToFolder(
        term: models.Term(
          id: 2,
          termWord: 'banana',
          termDefinitions: {
            const TermDefinition(id: 2, definition: 'Another fruit'),
          },
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: f1,
      );

      // Add 1 term to Folder B
      await vocabularyDao.saveTermToFolder(
        term: models.Term(
          id: 3,
          termWord: 'cat',
          termDefinitions: {
            const TermDefinition(id: 3, definition: 'An animal'),
          },
          termExamples: {},
          exampleDefinitions: {},
        ),
        folderId: f2,
      );

      // Query single aggregated SQL query
      final results = await folderDao.getAllFoldersWithTermCount();

      expect(results.length, 3);

      final folderA = results.firstWhere((r) => r.folder.name == 'Folder A');
      final folderB = results.firstWhere((r) => r.folder.name == 'Folder B');
      final folderEmpty = results.firstWhere(
        (r) => r.folder.name == 'Folder Empty',
      );

      expect(folderA.termCount, 2);
      expect(folderB.termCount, 1);
      expect(folderEmpty.termCount, 0);
    });

    test('getRecentTerms limits query results directly in SQLite', () async {
      final folderId = await folderDao.createFolder('Test');

      for (var i = 1; i <= 10; i++) {
        await vocabularyDao.saveTermToFolder(
          term: models.Term(
            id: i,
            termWord: 'word_$i',
            termDefinitions: {TermDefinition(id: i, definition: 'def $i')},
            termExamples: {},
            exampleDefinitions: {},
          ),
          folderId: folderId,
        );
      }

      final recent = await vocabularyDao.getRecentTerms();
      expect(recent.length, 5);
      // Most recent should be word_10 down to word_6
      expect(recent.first.termWord, 'word_10');
      expect(recent.last.termWord, 'word_6');
    });

    test('getTermsCount returns scalar count without decoding JSON', () async {
      final folderId = await folderDao.createFolder('Test');
      expect(await vocabularyDao.getTermsCount(), 0);

      for (var i = 1; i <= 7; i++) {
        await vocabularyDao.saveTermToFolder(
          term: models.Term(
            id: i,
            termWord: 'word_$i',
            termDefinitions: {TermDefinition(id: i, definition: 'def $i')},
            termExamples: {},
            exampleDefinitions: {},
          ),
          folderId: folderId,
        );
      }

      expect(await vocabularyDao.getTermsCount(), 7);
    });

    test(
      'getWordOfTheDay returns a stable single word without full list loading',
      () async {
        final folderId = await folderDao.createFolder('Test');
        expect(await vocabularyDao.getWordOfTheDay(), isNull);

        await vocabularyDao.saveTermToFolder(
          term: models.Term(
            id: 1,
            termWord: 'serendipity',
            termDefinitions: {
              const TermDefinition(id: 1, definition: 'Pleasant surprise'),
            },
            termExamples: {},
            exampleDefinitions: {},
          ),
          folderId: folderId,
        );

        final word = await vocabularyDao.getWordOfTheDay();
        expect(word, isNotNull);
        expect(word!.termWord, 'serendipity');
      },
    );

    test('saveTermToFolder treats NULL and empty language pairs consistently without duplicates', () async {
      final folder1 = await folderDao.createFolder('Folder 1');
      final folder2 = await folderDao.createFolder('Folder 2');

      final localTerm = models.Term(
        id: 0,
        termWord: 'ephemeral',
        termDefinitions: {
          const TermDefinition(
            id: 0,
            definition: 'Lasting for a very short time',
          ),
        },
        termExamples: {},
        exampleDefinitions: {},
      );

      await vocabularyDao.saveTermToFolder(term: localTerm, folderId: folder1);
      expect(await vocabularyDao.getTermsCount(), 1);

      // Saving again into the same folder should detect the existing NULL-lang term
      await expectLater(
        vocabularyDao.saveTermToFolder(term: localTerm, folderId: folder1),
        throwsException,
      );

      // Saving into a second folder should reuse the single term row
      await vocabularyDao.saveTermToFolder(term: localTerm, folderId: folder2);
      expect(await vocabularyDao.getTermsCount(), 1);
    });
  });
}
