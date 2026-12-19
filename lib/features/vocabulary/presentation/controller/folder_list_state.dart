part of 'folder_list_cubit.dart';

/// Lightweight info class pairing a folder with its term count.
class FolderInfo {
  const new({required this.folder, required this.termCount});

  final Folder folder;
  final int termCount;
}

@immutable
sealed class FolderListState {
  const new();
}

final class FolderListInitial extends FolderListState {
  const new();
}

final class FolderListLoading extends FolderListState {
  const new();
}

final class FolderListLoaded extends FolderListState {
  const new({required this.folders});

  final List<FolderInfo> folders;
}

final class FolderListFailure extends FolderListState {
  const new({required this.message});

  final String message;
}
