part of 'vocabulary_cubit.dart';

@immutable
sealed class VocabularyState {
  const new({
    this.terms = const [],
    this.isSaving = false,
    this.isLoading = false,
    this.savedTerm,
    this.detailTerm,
    this.message,
  });

  final List<TermEntity> terms;
  final bool isSaving;
  final bool isLoading;
  final TermEntity? savedTerm;
  final TermEntity? detailTerm;
  final String? message;
}

final class VocabularyInitial extends VocabularyState {
  const new();
}

final class VocabularyLoading extends VocabularyState {
  const new({super.terms = const []}) : super(isLoading: true);
}

final class VocabularySaving extends VocabularyState {
  const new({super.terms = const []}) : super(isSaving: true);
}

final class VocabularyLoaded extends VocabularyState {
  const new({
    required super.terms,
    super.isSaving,
    super.isLoading,
    super.savedTerm,
    super.detailTerm,
    super.message,
  });
}

final class TermDetailLoaded extends VocabularyState {
  const new({super.terms = const [], required this.term})
    : super(detailTerm: term);
  final TermEntity term;
}

final class TermSavedSuccess extends VocabularyState {
  const new({super.terms = const [], required this.term})
    : super(savedTerm: term);
  final TermEntity term;
}

final class VocabularyFailure extends VocabularyState {
  const new({super.terms = const [], required String message})
    : super(message: message);
}
