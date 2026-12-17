part of 'folder_list_cubit.dart';

/// Lightweight info class pairing a folder with its term count.
class FolderInfo {
  final Folder folder;
  final int termCount;

  const FolderInfo({required this.folder, required this.termCount});
}

@immutable
sealed class FolderListState {
  const FolderListState();
}

final class FolderListInitial extends FolderListState {
  const FolderListInitial();
}

final class FolderListLoading extends FolderListState {
  const FolderListLoading();
}

final class FolderListLoaded extends FolderListState {
  final List<FolderInfo> folders;

  const FolderListLoaded({required this.folders});
}

final class FolderListFailure extends FolderListState {
  final String message;

  const FolderListFailure({required this.message});
}
