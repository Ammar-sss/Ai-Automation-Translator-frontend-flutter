import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

class HomeDashboardState {
  const new({
    this.recentTerms = const [],
    this.wordOfTheDay,
    this.isLoadingRecent = true,
  });

  final List<TermEntity> recentTerms;
  final TermEntity? wordOfTheDay;
  final bool isLoadingRecent;
}

@injectable
class HomeCubit extends Cubit<HomeDashboardState> {
  new({required this.vocabularyRepository, required this.practiceStreakService})
    : super(const HomeDashboardState());

  final VocabularyRepository vocabularyRepository;
  final PracticeStreakService practiceStreakService;

  Future<void> loadDashboardData() async {
    if (isClosed) return;

    emit(
      HomeDashboardState(
        recentTerms: state.recentTerms,
        wordOfTheDay: state.wordOfTheDay,
        isLoadingRecent: state.recentTerms.isEmpty,
      ),
    );

    try {
      await practiceStreakService.getPracticedDates();
      if (isClosed) return;

      final recentResult = await vocabularyRepository.getLocalRecentTerms();
      final wordResult = await vocabularyRepository.getLocalWordOfTheDay();
      if (isClosed) return;

      final recentTerms = recentResult.match((failure) {
        AppLogger.warning(
          'HomeCubit.loadDashboardData recent terms failed',
          failure,
        );
        return <TermEntity>[];
      }, (terms) => terms);
      final wordOfTheDay = wordResult.match((failure) {
        AppLogger.warning(
          'HomeCubit.loadDashboardData word of the day failed',
          failure,
        );
        return null;
      }, (term) => term);

      emit(
        HomeDashboardState(
          recentTerms: recentTerms,
          wordOfTheDay: wordOfTheDay,
          isLoadingRecent: false,
        ),
      );
    } on Object catch (error, stackTrace) {
      AppLogger.error('HomeCubit.loadDashboardData', error, stackTrace);
      if (!isClosed) {
        emit(
          HomeDashboardState(
            recentTerms: state.recentTerms,
            wordOfTheDay: state.wordOfTheDay,
            isLoadingRecent: false,
          ),
        );
      }
    }
  }
}
