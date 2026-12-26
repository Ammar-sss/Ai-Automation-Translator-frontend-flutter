part of 'folder_cubit.dart';

/// Lightweight info class pairing a folder with its term count.
class FolderInfo {
  const new({required this.folder, required this.termCount});

  final FolderEntity folder;
  final int termCount;
}

@immutable
sealed class FolderState {
  const new({
    this.folders = const [],
    this.currentFolderId,
    this.currentFolderTerms = const [],
    this.isLoading = false,
    this.message,
  });

  final List<FolderInfo> folders;
  final int? currentFolderId;
  final List<TermEntity> currentFolderTerms;
  final bool isLoading;
  final String? message;
}

final class FolderInitial extends FolderState {
  const new();
}

final class FolderLoading extends FolderState {
  const new({
    required super.folders,
    super.currentFolderId,
    super.currentFolderTerms,
  }) : super(isLoading: true);
}

final class FoldersLoaded extends FolderState {
  const new({
    required super.folders,
    super.currentFolderId,
    super.currentFolderTerms,
    super.isLoading = false,
    super.message,
  });
}

final class FolderTermsLoading extends FolderState {
  const new({
    required super.folders,
    required this.folderId,
    super.currentFolderTerms,
  }) : super(currentFolderId: folderId, isLoading: true);
  final int folderId;
}

final class FolderTermsLoaded extends FolderState {
  const new({
    required super.folders,
    required this.folderId,
    required this.terms,
  }) : super(
         currentFolderId: folderId,
         currentFolderTerms: terms,
         isLoading: false,
       );

  final int folderId;
  final List<TermEntity> terms;
}

final class FolderFailure extends FolderState {
  const new({
    required super.folders,
    super.currentFolderId,
    super.currentFolderTerms,
    required String message,
  }) : super(isLoading: false, message: message);
}
