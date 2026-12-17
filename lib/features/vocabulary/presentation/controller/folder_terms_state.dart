part of 'folder_terms_cubit.dart';

@immutable
sealed class FolderTermsState {
  const FolderTermsState();
}

final class FolderTermsInitial extends FolderTermsState {
  const FolderTermsInitial();
}

final class FolderTermsLoading extends FolderTermsState {
  final int folderId;

  const FolderTermsLoading({required this.folderId});
}

final class FolderTermsLoaded extends FolderTermsState {
  final int folderId;
  final List<Term> terms;

  const FolderTermsLoaded({required this.folderId, required this.terms});
}

final class FolderTermsFailure extends FolderTermsState {
  final String message;

  const FolderTermsFailure({required this.message});
}
