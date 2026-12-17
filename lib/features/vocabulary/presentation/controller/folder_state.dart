part of 'folder_cubit.dart';

/// Lightweight info class pairing a folder with its term count.
class FolderInfo {
  final Folder folder;
  final int termCount;

  const FolderInfo({required this.folder, required this.termCount});
}

@immutable
sealed class FolderState {
  final List<FolderInfo> folders;
  final int? currentFolderId;
  final List<Term> currentFolderTerms;
  final bool isLoading;
  final String? message;

  const FolderState({
    this.folders = const [],
    this.currentFolderId,
    this.currentFolderTerms = const [],
    this.isLoading = false,
    this.message,
  });
}

final class FolderInitial extends FolderState {
  const FolderInitial();
}

final class FolderLoading extends FolderState {
  const FolderLoading({
    required super.folders,
    super.currentFolderId,
    super.currentFolderTerms,
  }) : super(isLoading: true);
}

final class FoldersLoaded extends FolderState {
  const FoldersLoaded({
    required super.folders,
    super.currentFolderId,
    super.currentFolderTerms,
    super.isLoading = false,
    super.message,
  });
}

final class FolderTermsLoading extends FolderState {
  final int folderId;
  const FolderTermsLoading({
    required super.folders,
    required this.folderId,
    super.currentFolderTerms,
  }) : super(currentFolderId: folderId, isLoading: true);
}

final class FolderTermsLoaded extends FolderState {
  final int folderId;
  final List<Term> terms;

  const FolderTermsLoaded({
    required super.folders,
    required this.folderId,
    required this.terms,
  }) : super(
         currentFolderId: folderId,
         currentFolderTerms: terms,
         isLoading: false,
       );
}

final class FolderFailure extends FolderState {
  const FolderFailure({
    required super.folders,
    super.currentFolderId,
    super.currentFolderTerms,
    required String message,
  }) : super(isLoading: false, message: message);
}
