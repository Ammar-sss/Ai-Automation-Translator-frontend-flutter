import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

class FolderRepositoryImpl implements FolderRepository {
  final FolderLocalDataSource _localDataSource;

  FolderRepositoryImpl({FolderLocalDataSource? localDataSource})
    : _localDataSource = localDataSource ?? FolderLocalDataSourceImpl();

  FolderEntity _mapFolderToEntity(Folder f) =>
      FolderEntity(id: f.id, name: f.name, createdAt: f.createdAt);

  TermEntity _mapTermToEntity(Term t) => TermEntity(
    id: t.id,
    termWord: t.termWord,
    sourceLanguage: t.sourceLanguage,
    targetLanguage: t.targetLanguage,
    definitions: t.termDefinitions.map((d) => d.definition).toSet(),
    examples: t.termExamples.map((e) => e.exampleSentence).toSet(),
    exampleDefinitions: t.exampleDefinitions
        .map((ed) => ed.exampleDefinition)
        .toSet(),
  );

  Term _mapEntityToTerm(TermEntity e) => Term(
    id: e.id,
    termWord: e.termWord,
    sourceLanguage: e.sourceLanguage,
    targetLanguage: e.targetLanguage,
    termDefinitions: e.definitions
        .map((d) => TermDefinition(id: 0, definition: d))
        .toSet(),
    termExamples: e.examples
        .map((ex) => Example(id: 0, exampleSentence: ex))
        .toSet(),
    exampleDefinitions: e.exampleDefinitions
        .map((ed) => ExampleDefinition(id: 0, exampleDefinition: ed))
        .toSet(),
  );

  @override
  Future<List<({FolderEntity folder, int termCount})>>
  getAllFoldersWithTermCount() async {
    final results = await _localDataSource.getAllFoldersWithTermCount();
    return results
        .map(
          (r) => (folder: _mapFolderToEntity(r.folder), termCount: r.termCount),
        )
        .toList();
  }

  @override
  Future<List<FolderEntity>> getAllFolders() async {
    final folders = await _localDataSource.getAllFolders();
    return folders.map(_mapFolderToEntity).toList();
  }

  @override
  Future<int> createFolder(String name) async {
    return await _localDataSource.createFolder(name);
  }

  @override
  Future<bool> renameFolder(int folderId, String newName) async {
    return await _localDataSource.renameFolder(folderId, newName);
  }

  @override
  Future<void> deleteFolder(int folderId) async {
    await _localDataSource.deleteFolder(folderId);
  }

  @override
  Future<List<TermEntity>> getTermsByFolderId(int folderId) async {
    final terms = await _localDataSource.getTermsByFolderId(folderId);
    return terms.map(_mapTermToEntity).toList();
  }

  @override
  Future<void> saveTermToFolder({
    required TermEntity term,
    required int folderId,
  }) async {
    await _localDataSource.saveTermToFolder(
      term: _mapEntityToTerm(term),
      folderId: folderId,
    );
  }

  @override
  Future<void> removeTermFromFolder({
    required int termId,
    required int folderId,
    String? termWord,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    await _localDataSource.removeTermFromFolder(
      termId: termId,
      folderId: folderId,
      termWord: termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }

  @override
  Future<List<int>> getFolderIdsForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    return await _localDataSource.getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }
}
