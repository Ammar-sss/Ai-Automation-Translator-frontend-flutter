import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

abstract class FolderLocalDataSource {
  Future<List<({Folder folder, int termCount})>> getAllFoldersWithTermCount();
  Future<List<Folder>> getAllFolders();
  Future<int> createFolder(String name);
  Future<bool> renameFolder(int folderId, String newName);
  Future<void> deleteFolder(int folderId);
  Future<List<Term>> getTermsByFolderId(int folderId);
  Future<void> saveTermToFolder({required Term term, required int folderId});
  Future<void> removeTermFromFolder({
    required int termId,
    required int folderId,
    String? termWord,
    String? sourceLanguage,
    String? targetLanguage,
  });
  Future<List<int>> getFolderIdsForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  });
}

class FolderLocalDataSourceImpl implements FolderLocalDataSource {
  final AppDatabase _db;

  FolderLocalDataSourceImpl({AppDatabase? db})
    : _db = db ?? AppDatabase.instance;

  @override
  Future<List<({Folder folder, int termCount})>>
  getAllFoldersWithTermCount() async {
    return await _db.getAllFoldersWithTermCount();
  }

  @override
  Future<List<Folder>> getAllFolders() async {
    return await _db.getAllFolders();
  }

  @override
  Future<int> createFolder(String name) async {
    return await _db.createFolder(name);
  }

  @override
  Future<bool> renameFolder(int folderId, String newName) async {
    return await _db.renameFolder(folderId, newName);
  }

  @override
  Future<void> deleteFolder(int folderId) async {
    await _db.deleteFolder(folderId);
  }

  @override
  Future<List<Term>> getTermsByFolderId(int folderId) async {
    return await _db.getTermsByFolderId(folderId);
  }

  @override
  Future<void> saveTermToFolder({
    required Term term,
    required int folderId,
  }) async {
    await _db.saveTermToFolder(term: term, folderId: folderId);
  }

  @override
  Future<void> removeTermFromFolder({
    required int termId,
    required int folderId,
    String? termWord,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    await _db.removeTermFromFolder(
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
    return await _db.getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }
}
