import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

part 'vocabulary_dao.g.dart';

@DriftAccessor(tables: [Folders, Terms, TermFolders])
@injectable
class VocabularyDao extends DatabaseAccessor<AppDatabase>
    with _$VocabularyDaoMixin {
  new(super.attachedDatabase);

  String? _normalizeLang(String? language) {
    final trimmed = language?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Expression<bool> _termPairWhere(
    Terms table,
    String word, {
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    final source = _normalizeLang(sourceLanguage);
    final target = _normalizeLang(targetLanguage);
    var where = table.termWord.equals(word);
    where = source != null
        ? where & table.sourceLanguage.equals(source)
        : where &
              (table.sourceLanguage.isNull() | table.sourceLanguage.equals(''));
    where = target != null
        ? where & table.targetLanguage.equals(target)
        : where &
              (table.targetLanguage.isNull() | table.targetLanguage.equals(''));
    return where;
  }

  static List<Term> _decodeTermRows(List<TermRow> rows) {
    return rows.map((row) {
      final json = jsonDecode(row.termData) as Map<String, dynamic>;
      json['id'] = row.cloudId;
      return Term.fromJson(json);
    }).toList();
  }

  Term _termFromRow(TermRow row) => _decodeTermRows([row]).first;

  bool _sameTermContent(Term first, Term second) {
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

  Future<void> saveTermToFolder({
    required Term term,
    required int folderId,
  }) async {
    await transaction(() async {
      final cleanWord = term.termWord.trim().toLowerCase();
      final source = _normalizeLang(term.sourceLanguage);
      final target = _normalizeLang(term.targetLanguage);
      final matchingRows =
          await (select(terms)..where(
                (table) => _termPairWhere(
                  table,
                  cleanWord,
                  sourceLanguage: source,
                  targetLanguage: target,
                ),
              ))
              .get();

      TermRow? reusableRow;
      for (final row in matchingRows) {
        final existingLink =
            await (select(termFolders)..where(
                  (entry) =>
                      entry.termId.equals(row.id) &
                      entry.folderId.equals(folderId),
                ))
                .getSingleOrNull();
        if (existingLink != null) {
          throw const AppException(
            'This term is already saved in that folder for the same language pair.',
          );
        }
        if (reusableRow == null && _sameTermContent(_termFromRow(row), term)) {
          reusableRow = row;
        }
      }

      final termId =
          reusableRow?.id ??
          await into(terms).insert(
            TermsCompanion.insert(
              termWord: cleanWord,
              sourceLanguage: Value(source),
              targetLanguage: Value(target),
              termData: jsonEncode(term.toJson()),
              cloudId: Value(term.id),
            ),
          );
      await into(
        termFolders,
      ).insert(TermFoldersCompanion.insert(termId: termId, folderId: folderId));
    });
  }

  Future<void> updateTerm(Term term) async {
    final cleanWord = term.termWord.trim().toLowerCase();
    final source = _normalizeLang(term.sourceLanguage);
    final target = _normalizeLang(term.targetLanguage);
    final rows =
        await (select(terms)..where(
              (table) =>
                  _termPairWhere(
                    table,
                    cleanWord,
                    sourceLanguage: source,
                    targetLanguage: target,
                  ) &
                  table.cloudId.equals(term.id > 0 ? term.id : 0),
            ))
            .get();

    if (rows.isNotEmpty) {
      await (update(
        terms,
      )..where((table) => table.id.equals(rows.first.id))).write(
        TermsCompanion(
          termData: Value(jsonEncode(term.toJson())),
          sourceLanguage: Value(source),
          targetLanguage: Value(target),
          cloudId: Value(term.id),
        ),
      );
      return;
    }

    final localRows =
        await (select(terms)..where(
              (table) =>
                  _termPairWhere(
                    table,
                    cleanWord,
                    sourceLanguage: source,
                    targetLanguage: target,
                  ) &
                  table.cloudId.equals(0),
            ))
            .get();

    TermRow? localRowToUpdate;
    for (final row in localRows) {
      if (_sameTermContent(_termFromRow(row), term)) {
        localRowToUpdate = row;
        break;
      }
    }
    localRowToUpdate ??= localRows.firstOrNull;

    if (localRowToUpdate != null) {
      await (update(
        terms,
      )..where((table) => table.id.equals(localRowToUpdate!.id))).write(
        TermsCompanion(
          termData: Value(jsonEncode(term.toJson())),
          sourceLanguage: Value(source),
          targetLanguage: Value(target),
          cloudId: Value(term.id),
        ),
      );
    } else {
      await into(terms).insert(
        TermsCompanion.insert(
          termWord: cleanWord,
          sourceLanguage: Value(source),
          targetLanguage: Value(target),
          termData: jsonEncode(term.toJson()),
          cloudId: Value(term.id),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  }

  Future<void> updateTermInFolder(Term term, {required int folderId}) async {
    final cleanWord = term.termWord.trim().toLowerCase();
    final source = _normalizeLang(term.sourceLanguage);
    final target = _normalizeLang(term.targetLanguage);
    final rows =
        await (select(terms)..where(
              (table) => _termPairWhere(
                table,
                cleanWord,
                sourceLanguage: source,
                targetLanguage: target,
              ),
            ))
            .get();

    for (final row in rows) {
      final link =
          await (select(termFolders)..where(
                (entry) =>
                    entry.termId.equals(row.id) &
                    entry.folderId.equals(folderId),
              ))
              .getSingleOrNull();
      if (link == null) continue;

      await (update(terms)..where((table) => table.id.equals(row.id))).write(
        TermsCompanion(
          termData: Value(jsonEncode(term.toJson())),
          sourceLanguage: Value(source),
          targetLanguage: Value(target),
          cloudId: Value(term.id),
        ),
      );
      return;
    }
  }

  Future<void> updateTerms(List<Term> termList) async {
    await transaction(() async {
      for (final term in termList) {
        await updateTerm(term);
      }
    });
  }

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
        final query = select(terms)
          ..where(
            (table) => table.termWord.equals(termWord.trim().toLowerCase()),
          );
        final source = _normalizeLang(sourceLanguage);
        final target = _normalizeLang(targetLanguage);
        if (source != null) {
          query.where((table) => table.sourceLanguage.equals(source));
        }
        if (target != null) {
          query.where((table) => table.targetLanguage.equals(target));
        }

        for (final row in await query.get()) {
          final link =
              await (select(termFolders)..where(
                    (entry) =>
                        entry.termId.equals(row.id) &
                        entry.folderId.equals(folderId),
                  ))
                  .getSingleOrNull();
          if (link != null) {
            effectiveTermId = row.id;
            break;
          }
        }
      } else {
        effectiveTermId = termId > 0 ? termId : null;
      }
      if (effectiveTermId == null) return;

      await (delete(termFolders)..where(
            (entry) =>
                entry.termId.equals(effectiveTermId!) &
                entry.folderId.equals(folderId),
          ))
          .go();
      final remainingLinks = await (select(
        termFolders,
      )..where((entry) => entry.termId.equals(effectiveTermId!))).get();
      if (remainingLinks.isEmpty) {
        await (delete(
          terms,
        )..where((table) => table.id.equals(effectiveTermId!))).go();
      }
    });
  }

  Future<void> deleteTermCompletely(int termId) async {
    await transaction(() async {
      await (delete(
        termFolders,
      )..where((entry) => entry.termId.equals(termId))).go();
      await (delete(terms)..where((table) => table.id.equals(termId))).go();
    });
  }

  Future<void> deleteTermByWordAndLang(
    String word,
    String? sourceLanguage,
    String? targetLanguage, [
    int? cloudId,
  ]) async {
    final cleanWord = word.trim().toLowerCase();
    final source = _normalizeLang(sourceLanguage);
    final target = _normalizeLang(targetLanguage);
    final query = select(terms)
      ..where(
        (table) =>
            _termPairWhere(
              table,
              cleanWord,
              sourceLanguage: source,
              targetLanguage: target,
            ) &
            (cloudId == null
                ? const Constant(true)
                : table.cloudId.equals(cloudId)),
      );
    final rows = await query.get();
    if (rows.isNotEmpty) await deleteTermCompletely(rows.first.id);
  }

  Future<void> resetTermCloudStatus(int termId) async {
    await (update(terms)..where((table) => table.cloudId.equals(termId))).write(
      const TermsCompanion(cloudId: Value(0)),
    );
  }

  Future<List<Term>> getTermsByFolderId(int folderId) async {
    final query = select(terms).join([
      innerJoin(termFolders, termFolders.termId.equalsExp(terms.id)),
    ])..where(termFolders.folderId.equals(folderId));
    final rows = await query.get();
    final termRows = rows.map((row) => row.readTable(terms)).toList();
    if (termRows.length < 20) {
      return _decodeTermRows(termRows);
    }
    return await compute(_decodeTermRows, termRows);
  }

  Future<List<int>> getFolderIdsForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final cleanWord = termWord.trim().toLowerCase();
    final query =
        select(termFolders)
            .join([innerJoin(terms, terms.id.equalsExp(termFolders.termId))])
          ..where(
            _termPairWhere(
              terms,
              cleanWord,
              sourceLanguage: sourceLanguage,
              targetLanguage: targetLanguage,
            ),
          );
    final rows = await query.get();
    return rows.map((row) => row.readTable(termFolders).folderId).toList();
  }

  Future<bool> isTermInFolder({
    required String termWord,
    required int folderId,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final ids = await getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    return ids.contains(folderId);
  }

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

  Future<List<Folder>> getFoldersForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final query =
        select(folders).join([
          innerJoin(termFolders, termFolders.folderId.equalsExp(folders.id)),
          innerJoin(terms, terms.id.equalsExp(termFolders.termId)),
        ])..where(
          _termPairWhere(
            terms,
            termWord.trim().toLowerCase(),
            sourceLanguage: sourceLanguage,
            targetLanguage: targetLanguage,
          ),
        );
    final rows = await query.get();
    return rows.map((row) => row.readTable(folders)).toList();
  }

  Future<Term?> getExistingTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    final rows =
        await (select(terms)..where(
              (table) => _termPairWhere(
                table,
                termWord.trim().toLowerCase(),
                sourceLanguage: sourceLanguage,
                targetLanguage: targetLanguage,
              ),
            ))
            .get();
    if (rows.isEmpty) return null;
    for (final row in rows) {
      final term = _termFromRow(row);
      if (term.id <= 0) return term;
    }
    return _termFromRow(rows.first);
  }

  Future<List<Term>> searchTerms(String keyword) async {
    final rows =
        await (select(terms)..where(
              (table) => table.termWord.like('%${keyword.toLowerCase()}%'),
            ))
            .get();
    if (rows.length < 20) {
      return _decodeTermRows(rows);
    }
    return await compute(_decodeTermRows, rows);
  }

  Future<List<Term>> getAllTerms() async {
    final rows = await select(terms).get();
    if (rows.length < 20) {
      return _decodeTermRows(rows);
    }
    return await compute(_decodeTermRows, rows);
  }

  Future<List<Term>> getRecentTerms({int limit = 5}) async {
    final rows =
        await (select(terms)
              ..orderBy([(table) => OrderingTerm.desc(table.id)])
              ..limit(limit))
            .get();
    return _decodeTermRows(rows);
  }

  Future<int> getTermsCount() {
    final countExpression = terms.id.count();
    final query = selectOnly(terms)..addColumns([countExpression]);
    return query.getSingle().then(
      (result) => result.read(countExpression) ?? 0,
    );
  }

  Future<Term?> getWordOfTheDay() async {
    final count = await getTermsCount();
    if (count == 0) return null;
    final row = await (select(
      terms,
    )..limit(1, offset: DateTime.now().day % count)).getSingleOrNull();
    return row == null ? null : _termFromRow(row);
  }

  Stream<List<Term>> watchTermsByFolderId(int folderId) {
    final query = select(terms).join([
      innerJoin(termFolders, termFolders.termId.equalsExp(terms.id)),
    ])..where(termFolders.folderId.equals(folderId));
    return query.watch().map(
      (rows) => rows.map((row) => _termFromRow(row.readTable(terms))).toList(),
    );
  }
}
