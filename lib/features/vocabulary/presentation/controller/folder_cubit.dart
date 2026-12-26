import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

part 'folder_state.dart';

@injectable
class FolderCubit extends Cubit<FolderState> {
  new({required this.folderRepository}) : super(const FolderInitial());

  final FolderRepository folderRepository;
  FolderRepository get _folderRepository => folderRepository;

  List<FolderInfo> _cachedFolders = [];
  int? _currentFolderId;
  List<TermEntity> _currentFolderTerms = [];

  // ---------------------------------------------------------------------------
  // Folder operations
  // ---------------------------------------------------------------------------

  Future<void> loadFolders() async {
    _currentFolderId = null;
    _currentFolderTerms = [];
    emit(FolderLoading(folders: _cachedFolders));
    try {
      final folderData = await _folderRepository.getAllFoldersWithTermCount();
      _cachedFolders = folderData
          .map((d) => FolderInfo(folder: d.folder, termCount: d.termCount))
          .toList();

      emit(FoldersLoaded(folders: _cachedFolders));
    } on Object catch (e, st) {
      AppLogger.error('FolderCubit.loadFolders', e, st);
      emit(FolderFailure(folders: _cachedFolders, message: e.toString()));
    }
  }

  Future<int?> createFolder(String name) async {
    try {
      final trimmed = name.trim();
      if (trimmed.isEmpty) return null;
      final folderId = await _folderRepository.createFolder(trimmed);
      await loadFolders();
      return folderId;
    } on Object catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          message: 'Failed to create folder: $e',
        ),
      );
      return null;
    }
  }

  Future<void> renameFolder(int folderId, String newName) async {
    try {
      final trimmed = newName.trim();
      if (trimmed.isEmpty) return;
      await _folderRepository.renameFolder(folderId, trimmed);
      await loadFolders();
    } on Object catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          message: 'Failed to rename folder: $e',
        ),
      );
    }
  }

  Future<void> deleteFolder(int folderId) async {
    try {
      await _folderRepository.deleteFolder(folderId);
      if (_currentFolderId == folderId) {
        _currentFolderId = null;
        _currentFolderTerms = [];
      }
      await loadFolders();
    } on Object catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          message: 'Failed to delete folder: $e',
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Term-in-folder operations
  // ---------------------------------------------------------------------------

  Future<void> loadTermsInFolder(int folderId) async {
    _currentFolderId = folderId;
    emit(
      FolderTermsLoading(
        folders: _cachedFolders,
        folderId: folderId,
        currentFolderTerms: _currentFolderTerms,
      ),
    );
    try {
      final entities = await _folderRepository.getTermsByFolderId(folderId);
      _currentFolderTerms = entities;
      emit(
        FolderTermsLoaded(
          folders: _cachedFolders,
          folderId: folderId,
          terms: _currentFolderTerms,
        ),
      );
    } on Object catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: folderId,
          currentFolderTerms: _currentFolderTerms,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> saveTermToFolder({
    required TermEntity term,
    required int folderId,
  }) async {
    try {
      await _folderRepository.saveTermToFolder(term: term, folderId: folderId);
      await loadFolders();
    } on Object catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          message: 'Failed to save term to folder: $e',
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
      await loadFolders();
    } on Object catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: _currentFolderId,
          currentFolderTerms: _currentFolderTerms,
          message: 'Failed to remove term: $e',
        ),
      );
    }
  }

  Future<List<int>> getFolderIdsForTerm(
    String termWord, {
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    return await _folderRepository.getFolderIdsForTerm(
      termWord,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
  }

  Future<FolderEntity?> getFolderById(int id) async {
    final foldersData = await _folderRepository.getAllFolders();
    return foldersData.where((f) => f.id == id).firstOrNull;
  }

  void reset() {
    _cachedFolders = [];
    _currentFolderId = null;
    _currentFolderTerms = [];
    emit(const FolderInitial());
  }
}
