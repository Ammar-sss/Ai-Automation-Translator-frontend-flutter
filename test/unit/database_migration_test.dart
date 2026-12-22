import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart'
    as models;
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('AppDatabase schema initializes and migrates correctly', () async {
    final db = AppDatabase(executor: NativeDatabase.memory());
    expect(db, isNotNull);

    // Test creating a folder
    final folderId = await db.createFolder('Test Folder');
    expect(folderId, greaterThan(0));

    final folders = await db.getAllFolders();
    expect(folders.length, 1);
    expect(folders.first.name, 'Test Folder');

    await db.close();
  });

  test('version 5 migration preserves synced terms and folder links', () async {
    final oldDatabase = sqlite.sqlite3.openInMemory();
    oldDatabase.execute('PRAGMA foreign_keys = ON');
    oldDatabase.execute('''
      CREATE TABLE folders (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INTEGER))
      )
    ''');
    oldDatabase.execute('''
      CREATE TABLE terms (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        term_word TEXT NOT NULL,
        source_language TEXT,
        target_language TEXT,
        term_data TEXT NOT NULL,
        created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INTEGER)),
        UNIQUE (term_word, source_language, target_language)
      )
    ''');
    oldDatabase.execute('''
      CREATE TABLE term_folders (
        term_id INTEGER NOT NULL REFERENCES terms (id),
        folder_id INTEGER NOT NULL REFERENCES folders (id),
        PRIMARY KEY (term_id, folder_id)
      )
    ''');
    oldDatabase.execute(
      "INSERT INTO folders (id, name) VALUES (1, 'Synced terms')",
    );

    final syncedTerm = models.Term(
      id: 41,
      termWord: 'anus',
      sourceLanguage: 'ENGLISH',
      targetLanguage: 'ARABIC',
      termDefinitions: {
        const TermDefinition(id: 1, definition: 'Online meaning'),
      },
      termExamples: {Example(id: 1, exampleSentence: 'Example')},
      exampleDefinitions: {
        ExampleDefinition(id: 1, exampleDefinition: 'Context'),
      },
    );
    oldDatabase.execute(
      'INSERT INTO terms (id, term_word, source_language, target_language, term_data) '
      'VALUES (1, ?, ?, ?, ?)',
      ['anus', 'ENGLISH', 'ARABIC', jsonEncode(syncedTerm.toJson())],
    );
    oldDatabase.execute(
      'INSERT INTO term_folders (term_id, folder_id) VALUES (1, 1)',
    );
    oldDatabase.execute('PRAGMA user_version = 5');

    final db = AppDatabase(executor: NativeDatabase.opened(oldDatabase));
    final migratedTerms = await db.getTermsByFolderId(1);
    expect(migratedTerms.single.id, 41);
    expect(
      migratedTerms.single.termDefinitions.single.definition,
      'Online meaning',
    );

    final localFolderId = await db.createFolder('Local copy');
    await db.saveTermToFolder(
      term: models.Term(
        id: 0,
        termWord: 'anus',
        sourceLanguage: 'ENGLISH',
        targetLanguage: 'ARABIC',
        termDefinitions: {
          const TermDefinition(id: 0, definition: 'Local meaning'),
        },
        termExamples: {},
        exampleDefinitions: {},
      ),
      folderId: localFolderId,
    );
    expect((await db.getTermsByFolderId(localFolderId)).single.id, 0);

    await db.close();
  });
}
