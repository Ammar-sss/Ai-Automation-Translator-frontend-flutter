import 'package:flutter/foundation.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

@immutable
sealed class PracticeState {
  const PracticeState();
}

class PracticeInitial extends PracticeState {
  const PracticeInitial();
}

class PracticeLoading extends PracticeState {
  const PracticeLoading();
}

class PracticeLoaded extends PracticeState {
  final List<Term> deck;
  final int currentIndex;
  final bool isFlipped;
  final Set<int> masteredIndices;
  final List<Term> trickyTerms;
  final bool isSessionFinished;
  final Duration sessionDuration;

  const PracticeLoaded({
    required this.deck,
    required this.currentIndex,
    required this.isFlipped,
    required this.masteredIndices,
    required this.trickyTerms,
    required this.isSessionFinished,
    required this.sessionDuration,
  });

  PracticeLoaded copyWith({
    List<Term>? deck,
    int? currentIndex,
    bool? isFlipped,
    Set<int>? masteredIndices,
    List<Term>? trickyTerms,
    bool? isSessionFinished,
    Duration? sessionDuration,
  }) {
    return PracticeLoaded(
      deck: deck ?? this.deck,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      masteredIndices: masteredIndices ?? this.masteredIndices,
      trickyTerms: trickyTerms ?? this.trickyTerms,
      isSessionFinished: isSessionFinished ?? this.isSessionFinished,
      sessionDuration: sessionDuration ?? this.sessionDuration,
    );
  }
}

class PracticeFailure extends PracticeState {
  final String message;
  const PracticeFailure({required this.message});
}
