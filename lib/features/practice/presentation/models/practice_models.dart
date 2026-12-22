class Flashcard {
  const new({
    required this.term,
    required this.meaning,
    required this.translations,
    required this.example,
    required this.highlight,
    required this.exampleTranslation,
    this.imageUrl,
  });

  final String term;
  final String meaning; // short English gloss, shown in the summary
  final List<String> translations; // Arabic
  final String example;
  final String highlight; // text inside [example] to emphasise
  final String exampleTranslation; // Arabic
  final String? imageUrl;
}

/// A term the learner struggled with. [slowSeconds] == null means it was missed.
class TrickyTerm {
  const new({required this.term, required this.meaning, this.slowSeconds});

  final String term;
  final String meaning;
  final double? slowSeconds;

  bool get missed => slowSeconds == null;
}

class SessionResult {
  const new({
    required this.total,
    required this.mastered,
    required this.duration,
    required this.tricky,
    required this.missedCards,
    this.streakDays = 19,
    this.streakBonus = 100,
  });

  final int total;
  final int mastered;
  final Duration duration;
  final List<TrickyTerm> tricky;
  final List<Flashcard> missedCards;
  final int streakDays;
  final int streakBonus;

  int get toReview => total - mastered;
  double get accuracy => total == 0 ? 0 : mastered / total;
  int get xp => mastered;

  String get durationLabel {
    final m = duration.inMinutes;
    final s = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '${m}m ${s}s';
  }
}
