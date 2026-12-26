import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/home/presentation/controller/home_cubit.dart';
import 'package:smart_translator_test/features/home/presentation/pages/home.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

import '../support/either_test_helpers.dart';
import 'localized_test_app.dart';

class _MockFolderCubit extends MockCubit<FolderState> implements FolderCubit;

class _MockHomeCubit extends MockCubit<HomeDashboardState> implements HomeCubit;

class _MockVocabularyCubit extends MockCubit<VocabularyState>
    implements VocabularyCubit;

class _MemorySecureStorage extends SecureStorageService {
  new(this._practicedDates);

  final String _practicedDates;

  @override
  Future<String?> getPracticedDatesRaw() async => _practicedDates;
}

Future<Either<AppFailure, List<TermEntity>>> _emptyRecentTerms(
  Invocation _,
) async => right([]);

Future<Either<AppFailure, TermEntity?>> _emptyWordOfTheDay(
  Invocation _,
) async => right(null);

void main() {
  testWidgets(
    'streak weekdays follow Arabic calendar order and localize the badge',
    (tester) async {
      await initializeDateFormatting('ar');

      final today = DateTime.now();
      final monday = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: today.weekday - 1));
      final expectedWeekdays = List.generate(
        7,
        (index) => DateFormat.E('ar').format(monday.add(Duration(days: index))),
      );
      final todayKey =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final streakService = PracticeStreakService(
        storage: _MemorySecureStorage(todayKey),
      );
      await streakService.getPracticedDates();

      final folderCubit = _MockFolderCubit();
      when(() => folderCubit.state).thenReturn(const FolderInitial());

      final homeCubit = _MockHomeCubit();
      when(() => homeCubit.state)
          .thenReturn(const HomeDashboardState(isLoadingRecent: false));
      when(homeCubit.loadDashboardData).thenAnswer((_) async {});

      final vocabularyCubit = _MockVocabularyCubit();
      when(() => vocabularyCubit.state)
          .thenReturn(const VocabularyLoaded(terms: []));
      when(vocabularyCubit.getLocalRecentTerms).thenAnswer(_emptyRecentTerms);
      when(vocabularyCubit.getLocalWordOfTheDay).thenAnswer(_emptyWordOfTheDay);

      addTearDown(() async {
        streakService.dispose();
        await folderCubit.close();
        await homeCubit.close();
        await vocabularyCubit.close();
      });

      await tester.pumpWidget(
        LocalizedTestApp(
          locale: const Locale('ar'),
          home: ChangeNotifierProvider<PracticeStreakService>.value(
            value: streakService,
            child: MultiBlocProvider(
              providers: [
                BlocProvider<FolderCubit>.value(value: folderCubit),
                BlocProvider<HomeCubit>.value(value: homeCubit),
                BlocProvider<VocabularyCubit>.value(value: vocabularyCubit),
              ],
              child: const Home(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final weekdaysRow = find.byWidgetPredicate(
        (widget) =>
            widget is Row &&
            widget.mainAxisAlignment == MainAxisAlignment.spaceAround,
      );
      final renderedWeekdays = tester
          .widgetList<Text>(
            find.descendant(of: weekdaysRow, matching: find.byType(Text)),
          )
          .map((text) => text.data)
          .toList();

      expect(renderedWeekdays, expectedWeekdays);
      expect(find.text('تم التدريب'), findsOneWidget);
      expect(find.text('Practiced'), findsNothing);
    },
  );
}
