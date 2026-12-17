import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/app_database.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

part 'folder_state.dart';

class FolderCubit extends Cubit<FolderState> {
  final FolderRepository _folderRepository;
  FolderRepository get folderRepository => _folderRepository;

  List<FolderInfo> _cachedFolders = [];
  int? _currentFolderId;
  List<Term> _currentFolderTerms = [];

  FolderCubit({required this._folderRepository}) : super(const FolderInitial());

  Folder _mapEntityToFolder(FolderEntity e) =>
      Folder(id: e.id, name: e.name, createdAt: e.createdAt);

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

  // ---------------------------------------------------------------------------
  // Folder operations
  // ---------------------------------------------------------------------------

  Future<void> loadFolders() async {
    emit(
      FolderLoading(
        folders: _cachedFolders,
        currentFolderId: _currentFolderId,
        currentFolderTerms: _currentFolderTerms,
      ),
    );
    try {
      final folderData = await _folderRepository.getAllFoldersWithTermCount();
      _cachedFolders = folderData
          .map(
            (d) => FolderInfo(
              folder: _mapEntityToFolder(d.folder),
              termCount: d.termCount,
            ),
          )
          .toList();

      if (_currentFolderId != null) {
        emit(
          FolderTermsLoaded(
            folders: _cachedFolders,
            folderId: _currentFolderId!,
            terms: _currentFolderTerms,
          ),
        );
      } else {
        emit(FoldersLoaded(folders: _cachedFolders));
      }
    } catch (e, st) {
      AppLogger.error('FolderCubit.loadFolders', e, st);
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: _currentFolderId,
          currentFolderTerms: _currentFolderTerms,
          message: e.toString(),
        ),
      );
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
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: _currentFolderId,
          currentFolderTerms: _currentFolderTerms,
          message: 'Failed to create folder: ${e.toString()}',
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
    } catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: _currentFolderId,
          currentFolderTerms: _currentFolderTerms,
          message: 'Failed to rename folder: ${e.toString()}',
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
    } catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: _currentFolderId,
          currentFolderTerms: _currentFolderTerms,
          message: 'Failed to delete folder: ${e.toString()}',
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
      _currentFolderTerms = entities.map(_mapEntityToTerm).toList();
      emit(
        FolderTermsLoaded(
          folders: _cachedFolders,
          folderId: folderId,
          terms: _currentFolderTerms,
        ),
      );
    } catch (e) {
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
    required Term term,
    required int folderId,
  }) async {
    try {
      await _folderRepository.saveTermToFolder(
        term: _mapTermToEntity(term),
        folderId: folderId,
      );
      await loadTermsInFolder(folderId);
      await loadFolders();
    } catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: _currentFolderId,
          currentFolderTerms: _currentFolderTerms,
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
      await loadFolders();
    } catch (e) {
      emit(
        FolderFailure(
          folders: _cachedFolders,
          currentFolderId: _currentFolderId,
          currentFolderTerms: _currentFolderTerms,
          message: 'Failed to remove term: ${e.toString()}',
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

  Future<Folder?> getFolderById(int id) async {
    final foldersData = await _folderRepository.getAllFolders();
    final match = foldersData.where((f) => f.id == id).firstOrNull;
    return match != null ? _mapEntityToFolder(match) : null;
  }

  void reset() {
    _cachedFolders = [];
    _currentFolderId = null;
    _currentFolderTerms = [];
    emit(const FolderInitial());
  }
}
