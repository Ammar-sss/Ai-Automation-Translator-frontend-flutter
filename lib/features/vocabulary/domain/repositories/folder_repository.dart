import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

abstract class FolderRepository {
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
