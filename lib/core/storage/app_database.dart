import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// Table Definitions
// ---------------------------------------------------------------------------

/// Folders table – each folder has a unique name.
class Folders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Terms table – each entry stores its full data as JSON.
/// Separate folder entries may share a word and language pair.
@DataClassName('TermRow')
class Terms extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The word itself, stored in lowercase.
  TextColumn get termWord => text()();

  /// Source language for this translation entry.
  TextColumn get sourceLanguage => text().nullable()();

  /// Target language for this translation entry.
  TextColumn get targetLanguage => text().nullable()();

  /// The full AI response data serialized as a JSON string.
  TextColumn get termData => text()();

  /// Cloud sync identifier; zero means this term is local-only.
  IntColumn get cloudId => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Junction table for the Many-to-Many relationship between Terms and Folders.
/// This allows a term like "sister" to exist in both "People" and "Family" folders.
@DataClassName('TermFolderEntry')
class TermFolders extends Table {
  IntColumn get termId => integer().references(Terms, #id)();
  IntColumn get folderId => integer().references(Folders, #id)();

  @override
  Set<Column> get primaryKey => {termId, folderId};
}

// ---------------------------------------------------------------------------
// Database
// ---------------------------------------------------------------------------

@DriftDatabase(tables: [Folders, Terms, TermFolders])
class AppDatabase extends _$AppDatabase {
  new({QueryExecutor? executor}) : super(executor ?? _openConnection());

  @disposeMethod
  Future<void> dispose() => close();

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 5) {
        try {
          final columns = await customSelect('PRAGMA table_info(terms);').get();
          final columnNames = columns
              .map((row) => row.read<String>('name'))
              .toSet();
          if (!columnNames.contains('source_language')) {
            await m.addColumn(terms, terms.sourceLanguage);
          }
          if (!columnNames.contains('target_language')) {
            await m.addColumn(terms, terms.targetLanguage);
          }

          final tables = await customSelect(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='term_folders';",
          ).get();
          if (tables.isEmpty) {
            await m.createTable(termFolders);
          }
        } catch (e, st) {
          AppLogger.error('AppDatabase.onUpgrade($from -> $to)', e, st);
          rethrow;
        }
      }
      if (from < 7) {
        final columns = await customSelect('PRAGMA table_info(terms);').get();
        final columnNames = columns
            .map((row) => row.read<String>('name'))
            .toSet();
        if (!columnNames.contains('cloud_id')) {
          await m.addColumn(terms, terms.cloudId);
        }
      }
      if (from < 6) {
        await m.alterTable(TableMigration(terms));
      }
      if (from < 7) {
        await customStatement(r'''
          UPDATE terms
          SET cloud_id = CASE
            WHEN json_valid(term_data)
              THEN COALESCE(CAST(json_extract(term_data, '$.id') AS INTEGER), 0)
            ELSE 0
          END
        ''');
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_terms_cloud_id ON terms (cloud_id);',
        );
      }
    },
    beforeOpen: (details) async {
      // Ensure folder_id on junction table is indexed to prevent full table scans
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_term_folders_folder_id ON term_folders (folder_id);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_terms_cloud_id ON terms (cloud_id);',
      );
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'smart_translator');
  }

  /// Clears all tables in the local database.
  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(termFolders).go();
      await delete(terms).go();
      await delete(folders).go();
    });
  }
}
