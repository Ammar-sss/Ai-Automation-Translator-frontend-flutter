import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/home/presentation/controller/home_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

import '../support/either_test_helpers.dart';

class _MockVocabularyRepository extends Mock implements VocabularyRepository;

class _MemorySecureStorage extends SecureStorageService {
  new(this.practicedDates);

  final String? practicedDates;

  @override
  Future<String?> getPracticedDatesRaw() async => practicedDates;
}

void main() {
  late _MockVocabularyRepository vocabularyRepository;
  late PracticeStreakService practiceStreakService;
  late HomeCubit homeCubit;

  setUp(() {
    vocabularyRepository = _MockVocabularyRepository();
    practiceStreakService = PracticeStreakService(
      storage: _MemorySecureStorage(null),
    );
    homeCubit = HomeCubit(
      vocabularyRepository: vocabularyRepository,
      practiceStreakService: practiceStreakService,
    );
  });

  tearDown(() async {
    await homeCubit.close();
    practiceStreakService.dispose();
  });

  test('loads domain terms and initializes practiced dates', () async {
    const term = TermEntity(
      id: 1,
      termWord: 'hello',
      definitions: {'greeting'},
      examples: {},
      exampleDefinitions: {},
    );
    when(() => vocabularyRepository.getLocalRecentTerms())
        .thenAnswer((_) async => right([term]));
    when(() => vocabularyRepository.getLocalWordOfTheDay())
        .thenAnswer((_) async => right(term));

    final loadingStates = <bool>[];
    final loadedState = Completer<void>();
    final subscription = homeCubit.stream.listen((state) {
      loadingStates.add(state.isLoadingRecent);
      if (!state.isLoadingRecent) loadedState.complete();
    });

    await homeCubit.loadDashboardData();
    await loadedState.future;

    expect(loadingStates, [true, false]);
    expect(homeCubit.state.recentTerms, [term]);
    expect(homeCubit.state.wordOfTheDay, term);
    expect(homeCubit.state.isLoadingRecent, isFalse);
    verify(() => vocabularyRepository.getLocalRecentTerms()).called(1);
    verify(() => vocabularyRepository.getLocalWordOfTheDay()).called(1);
    await subscription.cancel();
  });

  test(
    'does not emit after closing while a repository read is pending',
    () async {
      final recentTerms = Completer<Either<AppFailure, List<TermEntity>>>();
      when(() => vocabularyRepository.getLocalRecentTerms())
          .thenAnswer((_) => recentTerms.future);
      when(() => vocabularyRepository.getLocalWordOfTheDay())
          .thenAnswer((_) async => right(null));

      final load = homeCubit.loadDashboardData();
      await Future<void>.delayed(Duration.zero);
      await homeCubit.close();
      recentTerms.complete(right([]));

      await expectLater(load, completes);
      expect(homeCubit.state.isLoadingRecent, isTrue);
    },
  );
}
