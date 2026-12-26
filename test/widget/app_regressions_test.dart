import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide left, right;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/features/practice/presentation/pages/practice_page.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/edit_profile_sheet.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';

import '../support/either_test_helpers.dart';
import 'localized_test_app.dart';

class _MockAudioPlayerService extends Mock implements AudioPlayerService;

class _MockPracticeStreakService extends Mock implements PracticeStreakService;

class _FakeUserRepository implements UserRepository {
  bool shouldFail = false;
  String? updatedUsername;

  @override
  Future<Either<AppFailure, UserEntity>> getProfile({
    bool forceRefresh = false,
  }) async {
    return right(
      UserEntity(
        id: 1,
        username: updatedUsername ?? 'Original Name',
        email: 'user@example.com',
        enabled: true,
      ),
    );
  }

  @override
  Future<Either<AppFailure, UserEntity>> updateProfile({
    required String username,
    String? email,
  }) async {
    if (shouldFail) {
      return left('Failed to update profile');
    }
    updatedUsername = username;
    return right(
      UserEntity(
        id: 1,
        username: username,
        email: 'user@example.com',
        enabled: true,
      ),
    );
  }

  @override
  Future<Either<AppFailure, Unit>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async => rightUnit();

  @override
  Future<Either<AppFailure, Unit>> deleteAccount({
    required String password,
  }) async => rightUnit();
}

void main() {
  group('PiiRedactor Tests', () {
    test('redacts bearer tokens, JWTs, emails, and passwords in text', () {
      const raw =
          'Authorization: Bearer abc.def.ghi email=alice@example.com "password": "MySecret123!"';
      final sanitized = PiiRedactor.sanitizeText(raw);

      expect(sanitized, isNot(contains('abc.def.ghi')));
      expect(sanitized, isNot(contains('alice@example.com')));
      expect(sanitized, isNot(contains('MySecret123!')));
      expect(sanitized, contains(PiiRedactor.redacted));
    });

    test('redacts sensitive map keys recursively', () {
      final sanitized = PiiRedactor.sanitizeValue({
        'email': 'alice@example.com',
        'password': 'secret',
        'nested': {'refreshToken': 'tok_123', 'termWord': 'hello'},
      }) as Map<String, dynamic>;

      expect(sanitized['email'], PiiRedactor.redacted);
      expect(sanitized['password'], PiiRedactor.redacted);
      expect(
        (sanitized['nested'] as Map)['refreshToken'],
        PiiRedactor.redacted,
      );
      expect((sanitized['nested'] as Map)['termWord'], 'hello');
    });
  });

  group('EditProfileSheet Tests', () {
    testWidgets('calls UserCubit.updateProfile and updates state on save', (
      tester,
    ) async {
      final repo = _FakeUserRepository();
      final userCubit = UserCubit(userRepository: repo);
      await userCubit.getProfile();
      addTearDown(userCubit.close);

      bool? result;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: BlocProvider<UserCubit>.value(
            value: userCubit,
            child: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () async {
                    result = await showModalBottomSheet<bool>(
                      context: ctx,
                      builder: (_) => BlocProvider<UserCubit>.value(
                        value: userCubit,
                        child: const EditProfileSheet(name: 'Original Name'),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'New Name');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(repo.updatedUsername, equals('New Name'));
      expect(result, isTrue);
      expect((userCubit.state as UserLoaded).user.username, equals('New Name'));
    });

    testWidgets('shows inline error and keeps sheet open when update fails', (
      tester,
    ) async {
      final repo = _FakeUserRepository()..shouldFail = true;
      final userCubit = UserCubit(userRepository: repo);
      await userCubit.getProfile();
      addTearDown(userCubit.close);

      await tester.pumpWidget(
        LocalizedTestApp(
          home: BlocProvider<UserCubit>.value(
            value: userCubit,
            child: const Scaffold(
              body: EditProfileSheet(name: 'Original Name'),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'New Name');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('Failed to update profile'), findsOneWidget);
      expect(userCubit.state, isA<UserLoaded>());
    });
  });

  group('PracticePage Local Terms Accuracy Tests', () {
    testWidgets(
      'counts all mastered local terms with id: 0 without colliding',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final localTerms = [
          const TermEntity(
            id: 0,
            termWord: 'alpha',
            sourceLanguage: 'ENGLISH',
            targetLanguage: 'ARABIC',
            definitions: {'First'},
            examples: {},
            exampleDefinitions: {},
          ),
          const TermEntity(
            id: 0,
            termWord: 'beta',
            sourceLanguage: 'ENGLISH',
            targetLanguage: 'ARABIC',
            definitions: {'Second'},
            examples: {},
            exampleDefinitions: {},
          ),
        ];

        final streakService = _MockPracticeStreakService();
        when(streakService.recordPracticeToday).thenAnswer((_) async {});
        when(streakService.getCurrentStreakDays).thenAnswer((_) async => 19);

        await tester.pumpWidget(
          LocalizedTestApp(
            home: PracticePage(
              initialTerms: localTerms,
              audioPlayerService: _MockAudioPlayerService(),
              streakService: streakService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.check_rounded));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.check_rounded));
        await tester.pumpAndSettle();

        expect(find.text('2'), findsWidgets);
        expect(find.text('Mastered'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('19 consecutive days learned'), findsOneWidget);
      },
    );
  });
}
