import 'package:flutter/foundation.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

@immutable
sealed class PracticeState {
  const new();
}

class PracticeInitial extends PracticeState {
  const new();
}

class PracticeLoading extends PracticeState {
  const new();
}

class PracticeLoaded extends PracticeState {
  const new({
    required this.deck,
    required this.currentIndex,
    required this.isFlipped,
    required this.masteredIndices,
    required this.trickyTerms,
    required this.isSessionFinished,
    required this.sessionDuration,
  });

  final List<Term> deck;
  final int currentIndex;
  final bool isFlipped;
  final Set<int> masteredIndices;
  final List<Term> trickyTerms;
  final bool isSessionFinished;
  final Duration sessionDuration;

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
  const new({required this.message});
  final String message;
}
