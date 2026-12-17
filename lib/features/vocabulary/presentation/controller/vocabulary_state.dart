part of 'vocabulary_cubit.dart';

@immutable
sealed class VocabularyState {
  final List<Term> terms;
  final bool isSaving;
  final bool isLoading;
  final Term? savedTerm;
  final Term? detailTerm;
  final String? message;

  const VocabularyState({
    this.terms = const [],
    this.isSaving = false,
    this.isLoading = false,
    this.savedTerm,
    this.detailTerm,
    this.message,
  });
}

final class VocabularyInitial extends VocabularyState {
  const VocabularyInitial();
}

final class VocabularyLoading extends VocabularyState {
  const VocabularyLoading({super.terms = const []}) : super(isLoading: true);
}

final class VocabularySaving extends VocabularyState {
  const VocabularySaving({super.terms = const []}) : super(isSaving: true);
}

final class VocabularyLoaded extends VocabularyState {
  const VocabularyLoaded({
    required super.terms,
    super.isSaving,
    super.isLoading,
    super.savedTerm,
    super.detailTerm,
    super.message,
  });
}

final class TermDetailLoaded extends VocabularyState {
  final Term term;
  const TermDetailLoaded({super.terms = const [], required this.term})
    : super(detailTerm: term);
}

final class TermSavedSuccess extends VocabularyState {
  final Term term;
  const TermSavedSuccess({super.terms = const [], required this.term})
    : super(savedTerm: term);
}

final class VocabularyFailure extends VocabularyState {
  const VocabularyFailure({super.terms = const [], required String message})
    : super(message: message);
}
