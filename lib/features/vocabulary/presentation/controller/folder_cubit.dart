import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

part 'folder_state.dart';

class FolderCubit extends Cubit<FolderState> {
  final FolderRepository _folderRepository;
  FolderRepository get folderRepository => _folderRepository;

  FolderCubit({required this._folderRepository}) : super(FolderInitial());

  // ---------------------------------------------------------------------------
  // Folder operations
  // ---------------------------------------------------------------------------

  Future<void> loadFolders() async {
    if (state is! FoldersLoaded) {
      emit(FolderLoading());
    }
    try {
      final folderData = await _folderRepository.getAllFoldersWithTermCount();
      final folderInfos = folderData
          .map((d) => FolderInfo(folder: d.folder, termCount: d.termCount))
          .toList();
      emit(FoldersLoaded(folders: folderInfos));
    } catch (e, st) {
      AppLogger.error('FolderCubit.loadFolders', e, st);
      if (state is! FoldersLoaded) {
        emit(FolderFailure(message: e.toString()));
      }
    }
  }

  Future<int?> createFolder(String name) async {
    try {
      final trimmed = name.trim();
      if (trimmed.isEmpty) return null;
      final folderId = await _folderRepository.createFolder(trimmed);
      await loadFolders();
      return folderId;
    } catch (e) {
      emit(FolderFailure(message: 'Failed to create folder: ${e.toString()}'));
      return null;
    }
  }

  Future<void> renameFolder(int folderId, String newName) async {
    try {
      final trimmed = newName.trim();
      if (trimmed.isEmpty) return;
      await _folderRepository.renameFolder(folderId, trimmed);
      await loadFolders();
    } catch (e) {
      emit(FolderFailure(message: 'Failed to rename folder: ${e.toString()}'));
    }
  }

  Future<void> deleteFolder(int folderId) async {
    try {
      await _folderRepository.deleteFolder(folderId);
      await loadFolders();
    } catch (e) {
      emit(FolderFailure(message: 'Failed to delete folder: ${e.toString()}'));
    }
  }

  // ---------------------------------------------------------------------------
  // Term-in-folder operations
  // ---------------------------------------------------------------------------

  Future<void> loadTermsInFolder(int folderId) async {
    emit(FolderTermsLoading(folderId: folderId));
    try {
      final terms = await _folderRepository.getTermsByFolderId(folderId);
      emit(FolderTermsLoaded(folderId: folderId, terms: terms));
    } catch (e) {
      emit(FolderFailure(message: e.toString()));
    }
  }

  Future<void> saveTermToFolder({
    required Term term,
    required int folderId,
  }) async {
    try {
      await _folderRepository.saveTermToFolder(term: term, folderId: folderId);
      // Reload the folder's terms
      await loadTermsInFolder(folderId);
    } catch (e) {
      emit(
        FolderFailure(
          message: 'Failed to save term to folder: ${e.toString()}',
        ),
      );
      rethrow;
    }
  }

  Future<void> removeTermFromFolder({
    required int termId,
    required int folderId,
    String? termWord,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    try {
      await _folderRepository.removeTermFromFolder(
        termId: termId,
        folderId: folderId,
        termWord: termWord,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      await loadTermsInFolder(folderId);
    } catch (e) {
      emit(FolderFailure(message: 'Failed to remove term: ${e.toString()}'));
    }
  }

  void reset() {
    emit(FolderInitial());
  }
}
