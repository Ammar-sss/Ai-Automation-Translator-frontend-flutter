import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

class FolderRepositoryImpl implements FolderRepository {
  final FolderLocalDataSource _localDataSource;

  FolderRepositoryImpl({FolderLocalDataSource? localDataSource})
    : _localDataSource = localDataSource ?? FolderLocalDataSourceImpl();

  @override
  Future<List<({Folder folder, int termCount})>>
  getAllFoldersWithTermCount() async {
    return await _localDataSource.getAllFoldersWithTermCount();
  }

  @override
  Future<List<Folder>> getAllFolders() async {
    return await _localDataSource.getAllFolders();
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
  Future<List<Term>> getTermsByFolderId(int folderId) async {
    return await _localDataSource.getTermsByFolderId(folderId);
  }

  @override
  Future<void> saveTermToFolder({
    required Term term,
    required int folderId,
  }) async {
    await _localDataSource.saveTermToFolder(term: term, folderId: folderId);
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
