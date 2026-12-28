import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';

import '../support/either_test_helpers.dart';

class MockUserRepository extends Mock implements UserRepository;

void main() {
  setUpAll(() {
    registerFallbackValue('new_name');
  });

  late MockUserRepository mockRepo;
  late UserCubit cubit;

  setUp(() {
    mockRepo = MockUserRepository();
    cubit = UserCubit(userRepository: mockRepo);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('initial state is UserInitial', () {
    expect(cubit.state, isA<UserInitial>());
  });

  group('getProfile', () {
    const userEntity = UserEntity(
      id: 1,
      username: 'john',
      email: 'john@example.com',
      enabled: true,
    );

    blocTest<UserCubit, UserState>(
      'emits [UserLoading, UserLoaded] on success',
      build: () {
        when(
          () => mockRepo.getProfile(forceRefresh: any(named: 'forceRefresh')),
        ).thenAnswer((_) async => right(userEntity));
        return cubit;
      },
      act: (c) => c.getProfile(),
      expect: () => [
        isA<UserLoading>(),
        isA<UserLoaded>().having((s) => s.user, 'user', same(userEntity)),
      ],
    );

    blocTest<UserCubit, UserState>(
      'emits [UserLoading, UserFailure] on error',
      build: () {
        when(
          () => mockRepo.getProfile(forceRefresh: any(named: 'forceRefresh')),
        ).thenAnswer((_) async => left('User not found'));
        return cubit;
      },
      act: (c) => c.getProfile(),
      expect: () => [
        isA<UserLoading>(),
        isA<UserFailure>().having(
          (s) => s.message,
          'message',
          'User not found',
        ),
      ],
    );

    test(
      'skips refetching profile within 5 minutes when already loaded',
      () async {
        when(
          () => mockRepo.getProfile(forceRefresh: any(named: 'forceRefresh')),
        ).thenAnswer((_) async => right(userEntity));

        await cubit.getProfile();
        verify(() => mockRepo.getProfile(forceRefresh: true)).called(1);

        // Second call within 5 minutes without forceRefresh should be a no-op
        await cubit.getProfile();
        verifyNoMoreInteractions(mockRepo);
      },
    );

    test('refetches profile when forceRefresh is true even if fresh', () async {
      when(() => mockRepo.getProfile(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => right(userEntity));

      await cubit.getProfile();
      await cubit.getProfile(forceRefresh: true);

      verify(() => mockRepo.getProfile(forceRefresh: true)).called(2);
    });
  });

  group('updateProfile', () {
    const updatedUserEntity = UserEntity(
      id: 1,
      username: 'john_new',
      email: 'john@example.com',
      enabled: true,
    );

    test('returns null and emits UserLoaded on success', () async {
      when(() => mockRepo.updateProfile(username: 'john_new'))
          .thenAnswer((_) async => right(updatedUserEntity));

      final result = await cubit.updateProfile('john_new');

      expect(result, isNull);
      expect(
        cubit.state,
        isA<UserLoaded>().having(
          (s) => s.user,
          'user',
          same(updatedUserEntity),
        ),
      );
      verify(() => mockRepo.updateProfile(username: 'john_new')).called(1);
    });
  });

  test('reset emits UserInitial', () {
    cubit.reset();
    expect(cubit.state, isA<UserInitial>());
  });
}
