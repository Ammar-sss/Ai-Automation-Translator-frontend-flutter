part of 'folder_terms_cubit.dart';

@immutable
sealed class FolderTermsState {
  const new();
}

final class FolderTermsInitial extends FolderTermsState {
  const new();
}

final class FolderTermsLoading extends FolderTermsState {
  const new({required this.folderId});

  final int folderId;
}

final class FolderTermsLoaded extends FolderTermsState {
  const new({required this.folderId, required this.terms});

  final int folderId;
  final List<TermEntity> terms;
}

final class FolderTermsFailure extends FolderTermsState {
  const new({required this.message});

  final String message;
}
