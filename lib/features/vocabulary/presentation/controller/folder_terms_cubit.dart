import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

part 'folder_terms_state.dart';

@injectable
class FolderTermsCubit extends Cubit<FolderTermsState> {
  new({required this.folderRepository}) : super(const FolderTermsInitial());

  final FolderRepository folderRepository;

  Future<void> loadTermsInFolder(int folderId) async {
    emit(FolderTermsLoading(folderId: folderId));
    try {
      final terms = await folderRepository.getTermsByFolderId(folderId);
      emit(FolderTermsLoaded(folderId: folderId, terms: terms));
    } on Object catch (e) {
      emit(FolderTermsFailure(message: AppFailure.fromError(e).message));
    }
  }

  Future<void> saveTermToFolder({
    required TermEntity term,
    required int folderId,
  }) async {
    try {
      await folderRepository.saveTermToFolder(term: term, folderId: folderId);
      await loadTermsInFolder(folderId);
    } on Object catch (e) {
      emit(FolderTermsFailure(message: AppFailure.fromError(e).message));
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
      await folderRepository.removeTermFromFolder(
        termId: termId,
        folderId: folderId,
        termWord: termWord,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      await loadTermsInFolder(folderId);
    } on Object catch (e) {
      emit(FolderTermsFailure(message: AppFailure.fromError(e).message));
    }
  }

  void reset() {
    emit(const FolderTermsInitial());
  }
}
