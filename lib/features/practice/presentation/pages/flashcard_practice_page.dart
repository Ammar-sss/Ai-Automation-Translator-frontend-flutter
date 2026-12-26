import 'package:material_ui/material_ui.dart';

import '../models/practice_models.dart';
import 'flashcard_session_screen.dart';
import 'flashcards_empty_screen.dart';

/// Entry point for the Practice tab/route.
/// Shows the empty state until the learner has saved [minimumCards] terms,
/// then starts a session with those cards.
class FlashcardPracticePage extends StatelessWidget {
  const new({
    super.key,
    required this.savedCards,
    this.minimumCards = 1,
    this.onTranslate,
    this.onBrowse,
    this.onAddWord,
    this.onSpeak,
    this.onSessionCompleted,
  });

  final List<Flashcard> savedCards;
  final int minimumCards;
  final VoidCallback? onTranslate;
  final VoidCallback? onBrowse;
  final ValueChanged<String>? onAddWord;
  final ValueChanged<String>? onSpeak;
  final Future<int> Function()? onSessionCompleted;

  @override
  Widget build(BuildContext context) {
    if (savedCards.length < minimumCards) {
      return FlashcardsEmptyScreen(
        savedCount: savedCards.length,
        requiredCount: minimumCards,
        onTranslate: onTranslate,
        onBrowse: onBrowse,
        onAddWord: onAddWord,
      );
    }
    return FlashcardSessionScreen(
      cards: savedCards,
      onSpeak: onSpeak,
      onSessionCompleted: onSessionCompleted,
    );
  }
}
