import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

part 'folder_list_state.dart';

class FolderListCubit extends Cubit<FolderListState> {
  final FolderRepository folderRepository;

  List<FolderInfo> _cachedFolders = [];
  List<FolderInfo> get cachedFolders => _cachedFolders;

  FolderListCubit({required this.folderRepository})
    : super(const FolderListInitial());

  Folder _mapEntityToFolder(FolderEntity e) =>
      Folder(id: e.id, name: e.name, createdAt: e.createdAt);

  Future<void> loadFolders() async {
    if (state is! FolderListLoaded) {
      emit(const FolderListLoading());
    }
    try {
      final folderData = await folderRepository.getAllFoldersWithTermCount();
      _cachedFolders = folderData
          .map(
            (d) => FolderInfo(
              folder: _mapEntityToFolder(d.folder),
              termCount: d.termCount,
            ),
          )
          .toList();
      emit(FolderListLoaded(folders: _cachedFolders));
    } catch (e, st) {
      AppLogger.error('FolderListCubit.loadFolders', e, st);
      emit(FolderListFailure(message: e.toString()));
    }
  }

  Future<int?> createFolder(String name) async {
    try {
      final trimmed = name.trim();
      if (trimmed.isEmpty) return null;
      final folderId = await folderRepository.createFolder(trimmed);
      await loadFolders();
      return folderId;
    } catch (e) {
      emit(
        FolderListFailure(message: 'Failed to create folder: ${e.toString()}'),
      );
      return null;
    }
  }

  Future<void> renameFolder(int folderId, String newName) async {
    try {
      final trimmed = newName.trim();
      if (trimmed.isEmpty) return;
      await folderRepository.renameFolder(folderId, trimmed);
      await loadFolders();
    } catch (e) {
      emit(
        FolderListFailure(message: 'Failed to rename folder: ${e.toString()}'),
      );
    }
  }

  Future<void> deleteFolder(int folderId) async {
    try {
      await folderRepository.deleteFolder(folderId);
      await loadFolders();
    } catch (e) {
      emit(
        FolderListFailure(message: 'Failed to delete folder: ${e.toString()}'),
      );
    }
  }

  Future<List<int>> getFolderIdsForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    return await folderRepository.getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }

  Future<Folder?> getFolderById(int id) async {
    final foldersData = await folderRepository.getAllFolders();
    final match = foldersData.where((f) => f.id == id).firstOrNull;
    return match != null ? _mapEntityToFolder(match) : null;
  }

  void reset() {
    _cachedFolders = [];
    emit(const FolderListInitial());
  }
}
