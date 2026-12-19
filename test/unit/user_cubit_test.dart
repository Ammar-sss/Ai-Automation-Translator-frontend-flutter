import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/util/api_response.dart';
import 'package:smart_translator_test/features/user/data/models/update_user_profile_request.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';

class MockUserRepository extends Mock implements UserRepository;

void main() {
  setUpAll(() {
    registerFallbackValue(UpdateUserProfile(username: 'new_name'));
  });

  late MockUserRepository mockRepo;
  late UserCubit cubit;

  setUp(() {
    mockRepo = MockUserRepository();
    cubit = UserCubit(userRepository: mockRepo);
  });

  tearDown(() {
    cubit.close();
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
        ).thenAnswer(
          (_) async => ApiResponse<UserEntity>(
            data: userEntity,
            message: 'Success',
            statusCode: 200,
          ),
        );
        return cubit;
      },
      act: (c) => c.getProfile(),
      expect: () => [
        isA<UserLoading>(),
        isA<UserLoaded>().having((s) => s.user.username, 'username', 'john'),
      ],
    );

    blocTest<UserCubit, UserState>(
      'emits [UserLoading, UserFailure] on error',
      build: () {
        when(
          () => mockRepo.getProfile(forceRefresh: any(named: 'forceRefresh')),
        ).thenThrow(Exception('User not found'));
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
  });

  group('updateProfile', () {
    const updatedUserEntity = UserEntity(
      id: 1,
      username: 'john_new',
      email: 'john@example.com',
      enabled: true,
    );
    final updateReq = UpdateUserProfile(username: 'john_new');

    test('returns null and emits UserLoaded on success', () async {
      when(
        () => mockRepo.updateProfile(
          username: any(named: 'username'),
          email: any(named: 'email'),
        ),
      ).thenAnswer(
        (_) async => ApiResponse<UserEntity>(
          data: updatedUserEntity,
          message: 'Success',
          statusCode: 200,
        ),
      );

      final result = await cubit.updateProfile(updateReq);

      expect(result, isNull);
      expect(
        cubit.state,
        isA<UserLoaded>().having(
          (s) => s.user.username,
          'username',
          'john_new',
        ),
      );
    });
  });

  test('reset emits UserInitial', () {
    cubit.reset();
    expect(cubit.state, isA<UserInitial>());
  });
}
