import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

part 'practice_state.dart';

@injectable
class PracticeCubit extends Cubit<PracticeState> {
  new({required this.folderRepository}) : super(const PracticeInitial());

  final FolderRepository folderRepository;

  Future<List<TermEntity>> loadFolderTerms(int folderId) async {
    emit(const PracticeLoading());
    try {
      final terms = await folderRepository.getTermsByFolderId(folderId);
      if (!isClosed) emit(PracticeLoaded(terms: terms));
      return terms;
    } on Object catch (error, stackTrace) {
      AppLogger.error('PracticeCubit.loadFolderTerms', error, stackTrace);
      if (!isClosed) {
        emit(PracticeFailure(message: AppFailure.fromError(error).message));
      }
      rethrow;
    }
  }
}
