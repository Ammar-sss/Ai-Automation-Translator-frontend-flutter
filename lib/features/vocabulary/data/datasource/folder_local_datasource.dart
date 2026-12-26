import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_dao.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/vocabulary_dao.dart';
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

@LazySingleton(as: FolderLocalDataSource)
class FolderLocalDataSourceImpl implements FolderLocalDataSource {
  new({required this.folderDao, required this.vocabularyDao});

  final FolderDao folderDao;
  final VocabularyDao vocabularyDao;

  @override
  Future<List<({Folder folder, int termCount})>>
  getAllFoldersWithTermCount() async {
    return await folderDao.getAllFoldersWithTermCount();
  }

  @override
  Future<List<Folder>> getAllFolders() async {
    return await folderDao.getAllFolders();
  }

  @override
  Future<int> createFolder(String name) async {
    return await folderDao.createFolder(name);
  }

  @override
  Future<bool> renameFolder(int folderId, String newName) async {
    return await folderDao.renameFolder(folderId, newName);
  }

  @override
  Future<void> deleteFolder(int folderId) async {
    await folderDao.deleteFolder(folderId);
  }

  @override
  Future<List<Term>> getTermsByFolderId(int folderId) async {
    return await vocabularyDao.getTermsByFolderId(folderId);
  }

  @override
  Future<void> saveTermToFolder({
    required Term term,
    required int folderId,
  }) async {
    await vocabularyDao.saveTermToFolder(term: term, folderId: folderId);
  }

  @override
  Future<void> removeTermFromFolder({
    required int termId,
    required int folderId,
    String? termWord,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    await vocabularyDao.removeTermFromFolder(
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
    return await vocabularyDao.getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }
}
