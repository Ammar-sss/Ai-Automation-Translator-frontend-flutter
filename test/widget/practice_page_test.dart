import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/features/practice/presentation/controller/practice_cubit.dart';
import 'package:smart_translator_test/features/practice/presentation/pages/practice_page.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

import 'localized_test_app.dart';

class MockElevenLabsService extends Mock implements ElevenLabsService;

class MockAudioPlayerService extends Mock implements AudioPlayerService;

class MockPracticeStreakService extends Mock implements PracticeStreakService;

class MockFolderRepository extends Mock implements FolderRepository;

void main() {
  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  group('PracticePage Widget Tests', () {
    testWidgets('empty initial deck does not record practice', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final streakService = MockPracticeStreakService();

      await tester.pumpWidget(
        LocalizedTestApp(
          home: PracticePage(
            initialTerms: const [],
            audioPlayerService: MockAudioPlayerService(),
            streakService: streakService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('apple'), findsNothing);
      verifyNever(streakService.recordPracticeToday);
    });

    testWidgets('empty folder deck does not record practice', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final folder = FolderEntity(
        id: 7,
        name: 'Empty',
        createdAt: DateTime(2025),
      );
      final repository = MockFolderRepository();
      final practiceCubit = PracticeCubit(folderRepository: repository);
      final audioPlayer = MockAudioPlayerService();
      final streakService = MockPracticeStreakService();
      addTearDown(practiceCubit.close);
      when(() => repository.getTermsByFolderId(folder.id))
          .thenAnswer((_) async => []);

      await tester.pumpWidget(
        LocalizedTestApp(
          home: BlocProvider.value(
            value: practiceCubit,
            child: PracticePage(
              folder: folder,
              audioPlayerService: audioPlayer,
              streakService: streakService,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('apple'), findsNothing);
      verify(() => repository.getTermsByFolderId(folder.id)).called(1);
      verifyNever(streakService.recordPracticeToday);
    });

    testWidgets('failed folder load does not record practice', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final folder = FolderEntity(
        id: 7,
        name: 'Unavailable',
        createdAt: DateTime(2025),
      );
      final repository = MockFolderRepository();
      final practiceCubit = PracticeCubit(folderRepository: repository);
      final audioPlayer = MockAudioPlayerService();
      final streakService = MockPracticeStreakService();
      addTearDown(practiceCubit.close);
      when(() => repository.getTermsByFolderId(folder.id))
          .thenThrow(StateError('database unavailable'));

      await tester.pumpWidget(
        LocalizedTestApp(
          home: BlocProvider.value(
            value: practiceCubit,
            child: PracticePage(
              folder: folder,
              audioPlayerService: audioPlayer,
              streakService: streakService,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      verify(() => repository.getTermsByFolderId(folder.id)).called(1);
      verifyNever(streakService.recordPracticeToday);
    });

    testWidgets(
      'PracticePage renders flashcard deck, plays TTS audio, and records streak only on completion',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final terms = [
          const TermEntity(
            id: 1,
            termWord: 'apple',
            sourceLanguage: 'en',
            targetLanguage: 'es',
            definitions: {'A red fruit'},
            examples: {},
            exampleDefinitions: {},
          ),
        ];

        final mockTts = MockElevenLabsService();
        final mockAudio = MockAudioPlayerService();
        final mockStreak = MockPracticeStreakService();
        final fakeBytes = Uint8List.fromList([1, 2, 3, 4]);

        when(() => mockTts.textToSpeech('apple', languageCode: 'en'))
            .thenAnswer((_) async => fakeBytes);
        when(() => mockAudio.playBytes(any())).thenAnswer((_) async {});
        when(mockStreak.recordPracticeToday).thenAnswer((_) async {});
        when(mockStreak.getCurrentStreakDays).thenAnswer((_) async => 3);

        await tester.pumpWidget(
          LocalizedTestApp(
            home: MultiRepositoryProvider(
              providers: [
                RepositoryProvider<ElevenLabsService>.value(value: mockTts),
              ],
              child: PracticePage(
                initialTerms: terms,
                audioPlayerService: mockAudio,
                streakService: mockStreak,
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify card front is visible and streak was NOT recorded prematurely
        expect(find.text('apple'), findsOneWidget);
        expect(find.text('1 / 1'), findsOneWidget);
        verifyNever(mockStreak.recordPracticeToday);

        // Tap speaker button and verify synthesized audio is played
        await tester.tap(find.byIcon(Icons.volume_up_rounded));
        await tester.pumpAndSettle();
        verify(() => mockTts.textToSpeech('apple', languageCode: 'en'))
            .called(1);
        verify(() => mockAudio.playBytes(fakeBytes)).called(1);

        // Tap check icon ('Got It') to complete session
        await tester.tap(find.byIcon(Icons.check_rounded));
        await tester.pumpAndSettle();

        // Session summary mastered check and streak recorded on completion
        expect(find.text('1'), findsWidgets);
        expect(find.text('Mastered'), findsOneWidget);
        verify(mockStreak.recordPracticeToday).called(1);
      },
    );

    testWidgets('PracticePage shows error snackbar when TTS returns null', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final terms = [
        const TermEntity(
          id: 1,
          termWord: 'apple',
          sourceLanguage: 'en',
          targetLanguage: 'es',
          definitions: {'A red fruit'},
          examples: {},
          exampleDefinitions: {},
        ),
      ];

      final mockTts = MockElevenLabsService();
      final mockAudio = MockAudioPlayerService();
      final mockStreak = MockPracticeStreakService();

      when(() => mockTts.textToSpeech('apple', languageCode: 'en'))
          .thenAnswer((_) async => null);

      await tester.pumpWidget(
        LocalizedTestApp(
          home: MultiRepositoryProvider(
            providers: [
              RepositoryProvider<ElevenLabsService>.value(value: mockTts),
            ],
            child: PracticePage(
              initialTerms: terms,
              audioPlayerService: mockAudio,
              streakService: mockStreak,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.volume_up_rounded));
      await tester.pumpAndSettle();

      verifyNever(() => mockAudio.playBytes(any()));
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
