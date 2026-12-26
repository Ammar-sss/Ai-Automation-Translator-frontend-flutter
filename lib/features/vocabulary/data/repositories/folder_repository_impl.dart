import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/datasource/folder_local_datasource.dart';
import 'package:smart_translator_test/features/vocabulary/data/mappers/term_mapper.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

@LazySingleton(as: FolderRepository)
class FolderRepositoryImpl implements FolderRepository {
  new({required this.localDataSource});

  final FolderLocalDataSource localDataSource;

  FolderEntity _mapFolderToEntity(Folder f) =>
      FolderEntity(id: f.id, name: f.name, createdAt: f.createdAt);

  @override
  Future<List<({FolderEntity folder, int termCount})>>
  getAllFoldersWithTermCount() async {
    final results = await localDataSource.getAllFoldersWithTermCount();
    return results
        .map(
          (r) => (folder: _mapFolderToEntity(r.folder), termCount: r.termCount),
        )
        .toList();
  }

  @override
  Future<List<FolderEntity>> getAllFolders() async {
    final folders = await localDataSource.getAllFolders();
    return folders.map(_mapFolderToEntity).toList();
  }

  @override
  Future<int> createFolder(String name) async {
    return await localDataSource.createFolder(name);
  }

  @override
  Future<bool> renameFolder(int folderId, String newName) async {
    return await localDataSource.renameFolder(folderId, newName);
  }

  @override
  Future<void> deleteFolder(int folderId) async {
    await localDataSource.deleteFolder(folderId);
  }

  @override
  Future<List<TermEntity>> getTermsByFolderId(int folderId) async {
    final terms = await localDataSource.getTermsByFolderId(folderId);
    return terms.map(TermMapper.toEntity).toList();
  }

  @override
  Future<void> saveTermToFolder({
    required TermEntity term,
    required int folderId,
  }) async {
    await localDataSource.saveTermToFolder(
      term: TermMapper.toModel(term),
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
    await localDataSource.removeTermFromFolder(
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
    return await localDataSource.getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }
}
