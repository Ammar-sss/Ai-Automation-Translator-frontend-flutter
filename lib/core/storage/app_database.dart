import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart'
    as models;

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

  new _() : super(_openConnection());

  /// Singleton instance
  static final AppDatabase instance = AppDatabase._();

  @override
  int get schemaVersion => 6;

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
      if (from < 6) {
        await m.alterTable(TableMigration(terms));
      }
    },
    beforeOpen: (details) async {
      // Ensure folder_id on junction table is indexed to prevent full table scans
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_term_folders_folder_id ON term_folders (folder_id);',
      );
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'smart_translator');
  }

  // -------------------------------------------------------------------------
  // Folder Operations
  // -------------------------------------------------------------------------

  /// Creates a new folder. Returns the row id.
  Future<int> createFolder(String folderName) {
    return into(folders).insert(
      FoldersCompanion.insert(name: folderName),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Returns all folders ordered by name.
  Future<List<Folder>> getAllFolders() {
    return (select(folders)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  /// Returns all folders with their term count in a SINGLE SQL query.
  /// Eliminates the N+1 query and avoids decoding any JSON blobs for counting.
  Future<List<({Folder folder, int termCount})>>
  getAllFoldersWithTermCount() async {
    final countExp = termFolders.termId.count();
    final query =
        select(folders).join([
            leftOuterJoin(
              termFolders,
              termFolders.folderId.equalsExp(folders.id),
            ),
          ])
          ..groupBy([folders.id, folders.name, folders.createdAt])
          ..orderBy([OrderingTerm.asc(folders.name)])
          ..addColumns([countExp]);

    final rows = await query.get();
    return rows.map((row) {
      final folder = row.readTable(folders);
      final count = row.read(countExp) ?? 0;
      return (folder: folder, termCount: count);
    }).toList();
  }

  /// Renames a folder.
  Future<bool> renameFolder(int folderId, String newName) async {
    final count = await (update(folders)..where((t) => t.id.equals(folderId)))
        .write(FoldersCompanion(name: Value(newName)));
    return count > 0;
  }

  /// Deletes a folder and all its links in the junction table.
  Future<void> deleteFolder(int folderId) async {
    await transaction(() async {
      // Remove all links first
      await (delete(
        termFolders,
      )..where((t) => t.folderId.equals(folderId))).go();
      // Then remove the folder
      await (delete(folders)..where((t) => t.id.equals(folderId))).go();
    });
  }

  // -------------------------------------------------------------------------
  // Term Operations
  // -------------------------------------------------------------------------

  /// Checks whether a term with the given word and language pair is in a folder.
  /// Returns `true` if this exact term+pair is already in the given folder.
  Future<bool> isTermInFolderExact({
    required String termWord,
    required int folderId,
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    return isTermInFolder(
      termWord: termWord,
      folderId: folderId,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }

  String? _normalizeLang(String? lang) {
    final trimmed = lang?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  Expression<bool> _termPairWhere(
    Terms t,
    String cleanWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    final source = _normalizeLang(sourceLanguage);
    final target = _normalizeLang(targetLanguage);
    var where = t.termWord.equals(cleanWord);
    where = source != null
        ? where & t.sourceLanguage.equals(source)
        : where & (t.sourceLanguage.isNull() | t.sourceLanguage.equals(''));
    where = target != null
        ? where & t.targetLanguage.equals(target)
        : where & (t.targetLanguage.isNull() | t.targetLanguage.equals(''));
    return where;
  }

  bool _sameTermContent(models.Term first, models.Term second) {
    bool sameValues(
      Iterable<String> firstValues,
      Iterable<String> secondValues,
    ) {
      final firstSet = firstValues.toSet();
      final secondSet = secondValues.toSet();
      return firstSet.length == secondSet.length &&
          firstSet.containsAll(secondSet);
    }

    return first.id == second.id &&
        sameValues(
          first.termDefinitions.map((definition) => definition.definition),
          second.termDefinitions.map((definition) => definition.definition),
        ) &&
        sameValues(
          first.termExamples.map((example) => example.exampleSentence),
          second.termExamples.map((example) => example.exampleSentence),
        ) &&
        sameValues(
          first.exampleDefinitions.map(
            (definition) => definition.exampleDefinition,
          ),
          second.exampleDefinitions.map(
            (definition) => definition.exampleDefinition,
          ),
        );
  }

  /// Saves a term copy to a folder without merging different definitions.
  /// Identical content can be shared across folders; distinct content for the
  /// same word and language pair is stored separately.
  Future<void> saveTermToFolder({
    required models.Term term,
    required int folderId,
  }) async {
    await transaction(() async {
      final cleanWord = term.termWord.trim().toLowerCase();
      final normSource = _normalizeLang(term.sourceLanguage);
      final normTarget = _normalizeLang(term.targetLanguage);

      final matchingRows =
          await (select(terms)..where(
                (t) => _termPairWhere(
                  t,
                  cleanWord,
                  sourceLanguage: normSource,
                  targetLanguage: normTarget,
                ),
              ))
              .get();
      TermRow? reusableRow;
      for (final row in matchingRows) {
        final existingLink =
            await (select(termFolders)..where(
                  (t) => t.termId.equals(row.id) & t.folderId.equals(folderId),
                ))
                .getSingleOrNull();
        if (existingLink != null) {
          throw Exception(
            'This term is already saved in that folder for the same language pair.',
          );
        }
        final existingJson = jsonDecode(row.termData) as Map<String, dynamic>;
        final existingTerm = models.Term.fromJson(existingJson);
        if (reusableRow == null && _sameTermContent(existingTerm, term)) {
          reusableRow = row;
        }
      }

      // Reuse an identical entry, but never merge a different local meaning
      // into the synced or folder-local copy.
      final termId =
          reusableRow?.id ??
          await into(terms).insert(
            TermsCompanion.insert(
              termWord: cleanWord,
              sourceLanguage: Value(normSource),
              targetLanguage: Value(normTarget),
              termData: jsonEncode(term.toJson()),
            ),
          );
      await into(
        termFolders,
      ).insert(TermFoldersCompanion.insert(termId: termId, folderId: folderId));
    });
  }

  /// Gets all [models.Term]s belonging to a specific folder.
  Future<List<models.Term>> getTermsByFolderId(int folderId) async {
    final query = select(terms).join([
      innerJoin(termFolders, termFolders.termId.equalsExp(terms.id)),
    ])..where(termFolders.folderId.equals(folderId));

    final rows = await query.get();

    return rows.map((row) {
      final termRow = row.readTable(terms);
      final jsonMap = jsonDecode(termRow.termData) as Map<String, dynamic>;
      return models.Term.fromJson(jsonMap);
    }).toList();
  }

  /// Gets all folder IDs linked to a specific term word and target language.
  Future<List<int>> getFolderIdsForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final query = select(termFolders)
        .join([innerJoin(terms, terms.id.equalsExp(termFolders.termId))]);

    final cleanWord = termWord.trim().toLowerCase();
    var where = terms.termWord.equals(cleanWord);

    if (sourceLanguage != null && sourceLanguage.isNotEmpty) {
      where = where & terms.sourceLanguage.equals(sourceLanguage);
    } else {
      where =
          where &
          (terms.sourceLanguage.isNull() | terms.sourceLanguage.equals(''));
    }

    if (targetLanguage != null && targetLanguage.isNotEmpty) {
      where = where & terms.targetLanguage.equals(targetLanguage);
    } else {
      where =
          where &
          (terms.targetLanguage.isNull() | terms.targetLanguage.equals(''));
    }

    query.where(where);

    final rows = await query.get();
    return rows.map((row) => row.readTable(termFolders).folderId).toList();
  }

  /// Checks if a term word already exists in the local database.
  Future<models.Term?> getExistingTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final lowerWord = termWord.trim().toLowerCase();
    final query = select(terms)..where((t) => t.termWord.equals(lowerWord));
    if (sourceLanguage != null && sourceLanguage.isNotEmpty) {
      query.where((t) => t.sourceLanguage.equals(sourceLanguage));
    } else {
      query.where(
        (t) => t.sourceLanguage.isNull() | t.sourceLanguage.equals(''),
      );
    }
    if (targetLanguage != null && targetLanguage.isNotEmpty) {
      query.where((t) => t.targetLanguage.equals(targetLanguage));
    } else {
      query.where(
        (t) => t.targetLanguage.isNull() | t.targetLanguage.equals(''),
      );
    }
    final existingRows = await query.get();
    if (existingRows.isEmpty) return null;
    for (final row in existingRows) {
      final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
      final term = models.Term.fromJson(jsonMap);
      if (term.id <= 0) return term;
    }
    final jsonMap =
        jsonDecode(existingRows.first.termData) as Map<String, dynamic>;
    return models.Term.fromJson(jsonMap);
  }

  /// Checks if a term word is already linked to a specific folder.
  Future<bool> isTermInFolder({
    required String termWord,
    required int folderId,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final folderIds = await getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    return folderIds.contains(folderId);
  }

  /// Gets all folders that a specific term belongs to.
  Future<List<Folder>> getFoldersForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final query = select(folders).join([
      innerJoin(termFolders, termFolders.folderId.equalsExp(folders.id)),
      innerJoin(terms, terms.id.equalsExp(termFolders.termId)),
    ]);

    var where = terms.termWord.equals(termWord.toLowerCase());

    if (sourceLanguage != null && sourceLanguage.isNotEmpty) {
      where = where & terms.sourceLanguage.equals(sourceLanguage);
    } else {
      where =
          where &
          (terms.sourceLanguage.isNull() | terms.sourceLanguage.equals(''));
    }

    if (targetLanguage != null && targetLanguage.isNotEmpty) {
      where = where & terms.targetLanguage.equals(targetLanguage);
    } else {
      where =
          where &
          (terms.targetLanguage.isNull() | terms.targetLanguage.equals(''));
    }

    query.where(where);

    final rows = await query.get();
    return rows.map((row) => row.readTable(folders)).toList();
  }

  /// Updates the stored [models.Term] data in the local database.
  /// Used when a locally saved term is successfully synced with the cloud.
  Future<void> updateTerm(models.Term term) async {
    final cleanWord = term.termWord.trim().toLowerCase();
    final normSource = _normalizeLang(term.sourceLanguage);
    final normTarget = _normalizeLang(term.targetLanguage);
    final matchingRows =
        await (select(terms)..where(
              (t) => _termPairWhere(
                t,
                cleanWord,
                sourceLanguage: normSource,
                targetLanguage: normTarget,
              ),
            ))
            .get();
    TermRow? rowToUpdate;
    for (final row in matchingRows) {
      final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
      final storedTerm = models.Term.fromJson(jsonMap);
      if ((term.id > 0 && storedTerm.id == term.id) ||
          (term.id <= 0 && storedTerm.id <= 0)) {
        rowToUpdate = row;
        break;
      }
    }

    if (rowToUpdate != null) {
      await (update(terms)..where((t) => t.id.equals(rowToUpdate!.id))).write(
        TermsCompanion(
          termData: Value(jsonEncode(term.toJson())),
          sourceLanguage: Value(normSource),
          targetLanguage: Value(normTarget),
        ),
      );
    } else {
      await into(terms).insert(
        TermsCompanion.insert(
          termWord: cleanWord,
          sourceLanguage: Value(normSource),
          targetLanguage: Value(normTarget),
          termData: jsonEncode(term.toJson()),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  }

  Future<void> updateTermInFolder(
    models.Term term, {
    required int folderId,
  }) async {
    final cleanWord = term.termWord.trim().toLowerCase();
    final normSource = _normalizeLang(term.sourceLanguage);
    final normTarget = _normalizeLang(term.targetLanguage);
    final matchingRows =
        await (select(terms)..where(
              (t) => _termPairWhere(
                t,
                cleanWord,
                sourceLanguage: normSource,
                targetLanguage: normTarget,
              ),
            ))
            .get();

    for (final row in matchingRows) {
      final link =
          await (select(termFolders)..where(
                (t) => t.termId.equals(row.id) & t.folderId.equals(folderId),
              ))
              .getSingleOrNull();
      if (link == null) continue;

      await (update(terms)..where((t) => t.id.equals(row.id))).write(
        TermsCompanion(
          termData: Value(jsonEncode(term.toJson())),
          sourceLanguage: Value(normSource),
          targetLanguage: Value(normTarget),
        ),
      );
      return;
    }
  }

  /// Updates multiple [models.Term] data items in a single transaction.
  Future<void> updateTerms(List<models.Term> termList) async {
    await transaction(() async {
      for (final term in termList) {
        await updateTerm(term);
      }
    });
  }

  /// Removes a term from a specific folder (but keeps the term in the DB).
  /// If the term has no more folders, it is deleted entirely.
  Future<void> removeTermFromFolder({
    required int termId,
    required int folderId,
    String? termWord,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    await transaction(() async {
      int? effectiveTermId;

      if (termWord != null && termWord.trim().isNotEmpty) {
        final normSource = _normalizeLang(sourceLanguage);
        final normTarget = _normalizeLang(targetLanguage);
        final query = select(terms)
          ..where((t) => t.termWord.equals(termWord.trim().toLowerCase()));

        if (normSource != null && normSource.isNotEmpty) {
          query.where((t) => t.sourceLanguage.equals(normSource));
        }
        if (normTarget != null && normTarget.isNotEmpty) {
          query.where((t) => t.targetLanguage.equals(normTarget));
        }

        final rows = await query.get();
        if (rows.isNotEmpty) {
          // If multiple match, pick the one linked to this folder
          for (final row in rows) {
            final link =
                await (select(termFolders)..where(
                      (tf) =>
                          tf.termId.equals(row.id) &
                          tf.folderId.equals(folderId),
                    ))
                    .getSingleOrNull();
            if (link != null) {
              effectiveTermId = row.id;
              break;
            }
          }
        }
        if (effectiveTermId == null) return;
      } else {
        effectiveTermId = termId > 0 ? termId : null;
      }
      if (effectiveTermId == null) return;

      // Remove the link
      await (delete(termFolders)..where(
            (t) =>
                t.termId.equals(effectiveTermId!) & t.folderId.equals(folderId),
          ))
          .go();

      // Check if the term still belongs to any folder
      final remaining = await (select(
        termFolders,
      )..where((t) => t.termId.equals(effectiveTermId!))).get();

      // If orphaned, delete the term entirely
      if (remaining.isEmpty) {
        await (delete(terms)..where((t) => t.id.equals(effectiveTermId!))).go();
      }
    });
  }

  /// Clears all tables in the local database.
  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(termFolders).go();
      await delete(terms).go();
      await delete(folders).go();
    });
  }

  /// Deletes a term completely from all folders and the terms table.
  Future<void> deleteTermCompletely(int termId) async {
    await transaction(() async {
      await (delete(termFolders)..where((t) => t.termId.equals(termId))).go();
      await (delete(terms)..where((t) => t.id.equals(termId))).go();
    });
  }

  /// Deletes a term by word and languages.
  Future<void> deleteTermByWordAndLang(
    String word,
    String? sourceLanguage,
    String? targetLanguage, [
    int? cloudId,
  ]) async {
    final cleanWord = word.trim().toLowerCase();
    final normSource = _normalizeLang(sourceLanguage);
    final normTarget = _normalizeLang(targetLanguage);

    final query = select(terms)
      ..where(
        (t) => _termPairWhere(
          t,
          cleanWord,
          sourceLanguage: normSource,
          targetLanguage: normTarget,
        ),
      );
    final rows = await query.get();
    for (final row in rows) {
      final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
      final term = models.Term.fromJson(jsonMap);
      if (cloudId != null && term.id != cloudId) continue;
      await deleteTermCompletely(row.id);
      return;
    }
  }

  /// Resets a term's cloud sync ID to 0 when deleted from synced vocabulary,
  /// keeping it in local folders as an unsaved/local term.
  Future<void> resetTermCloudStatus(int termId) async {
    final allRows = await select(terms).get();
    for (final row in allRows) {
      try {
        final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
        final jsonId = (jsonMap['id'] as num?)?.toInt() ?? 0;
        if (jsonId == termId) {
          jsonMap['id'] = 0;
          final updatedJson = jsonEncode(jsonMap);
          await (update(terms)..where((t) => t.id.equals(row.id))).write(
            TermsCompanion(termData: Value(updatedJson)),
          );
        }
      } catch (e, st) {
        AppLogger.warning(
          'AppDatabase.resetTermCloudStatus skipped invalid JSON for term row ${row.id}',
          e,
          st,
        );
      }
    }
  }

  /// Searches for terms by keyword (partial match).
  Future<List<models.Term>> searchTerms(String keyword) async {
    final query = select(terms)
      ..where((t) => t.termWord.like('%${keyword.toLowerCase()}%'));

    final rows = await query.get();
    return rows.map((row) {
      final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
      return models.Term.fromJson(jsonMap);
    }).toList();
  }

  /// Gets all saved terms (regardless of folder).
  Future<List<models.Term>> getAllTerms() async {
    final rows = await select(terms).get();
    return rows.map((row) {
      final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
      return models.Term.fromJson(jsonMap);
    }).toList();
  }

  /// Returns the most recently saved terms, limited to [limit].
  /// Directly limits and sorts in SQLite so only [limit] JSON blobs are decoded.
  Future<List<models.Term>> getRecentTerms({int limit = 5}) async {
    final query = select(terms)
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(limit);

    final rows = await query.get();
    return rows.map((row) {
      final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
      return models.Term.fromJson(jsonMap);
    }).toList();
  }

  /// Returns total count of saved terms directly via SQLite COUNT(*).
  /// Fast O(1) query without loading or decoding any JSON blobs.
  Future<int> getTermsCount() async {
    final countExp = terms.id.count();
    final query = selectOnly(terms)..addColumns([countExp]);
    final result = await query.getSingle();
    final count = result.read(countExp) ?? 0;
    return count;
  }

  /// Returns the word of the day using a stable index based on day of month.
  /// Queries only a single row directly from SQLite without loading all terms.
  Future<models.Term?> getWordOfTheDay() async {
    final count = await getTermsCount();
    if (count == 0) return null;
    final dayOffset = DateTime.now().day % count;
    final query = select(terms)..limit(1, offset: dayOffset);
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    final jsonMap = jsonDecode(row.termData) as Map<String, dynamic>;
    return models.Term.fromJson(jsonMap);
  }

  /// Watches all terms in a folder reactively (stream).
  Stream<List<models.Term>> watchTermsByFolderId(int folderId) {
    final query = select(terms).join([
      innerJoin(termFolders, termFolders.termId.equalsExp(terms.id)),
    ])..where(termFolders.folderId.equals(folderId));

    return query.watch().map((rows) {
      return rows.map((row) {
        final termRow = row.readTable(terms);
        final jsonMap = jsonDecode(termRow.termData) as Map<String, dynamic>;
        return models.Term.fromJson(jsonMap);
      }).toList();
    });
  }

  /// Watches all folders reactively (stream).
  Stream<List<Folder>> watchAllFolders() {
    return (select(
      folders,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }
}
