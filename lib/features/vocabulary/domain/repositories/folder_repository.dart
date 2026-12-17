import '../entities/folder_entity.dart';
import '../entities/term_entity.dart';

abstract class FolderRepository {
  Future<List<({FolderEntity folder, int termCount})>>
  getAllFoldersWithTermCount();
  Future<List<FolderEntity>> getAllFolders();
  Future<int> createFolder(String name);
  Future<bool> renameFolder(int folderId, String newName);
  Future<void> deleteFolder(int folderId);
  Future<List<TermEntity>> getTermsByFolderId(int folderId);
  Future<void> saveTermToFolder({
    required TermEntity term,
    required int folderId,
  });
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
