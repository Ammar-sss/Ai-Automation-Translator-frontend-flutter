import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';

part 'user_state.dart';

@injectable
class UserCubit extends Cubit<UserState> {
  new({required this.userRepository}) : super(UserInitial());

  final UserRepository userRepository;
  DateTime? _fetchedAt;

  Future<void> getProfile({bool forceRefresh = false}) async {
    final fresh =
        _fetchedAt != null &&
        DateTime.now().difference(_fetchedAt!) < const Duration(minutes: 5);
    if (!forceRefresh && fresh && state is UserLoaded) return;
    if (state is! UserLoaded) emit(UserLoading());
    final result = await userRepository.getProfile(forceRefresh: true);
    if (isClosed) return;
    result.match(
      (failure) {
        if (state is! UserLoaded) emit(UserFailure(message: failure.message));
      },
      (user) {
        _fetchedAt = DateTime.now();
        emit(UserLoaded(user: user));
      },
    );
  }

  Future<String?> updateProfile(String username) async {
    final previousState = state;
    final result = await userRepository.updateProfile(username: username);
    if (isClosed) return null;
    return await result.match(
      (failure) {
        if (previousState is! UserLoaded) {
          emit(UserFailure(message: failure.message));
        }
        return failure.message;
      },
      (user) {
        emit(UserLoaded(user: user));
        return null;
      },
    );
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await userRepository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return await result.match((failure) => failure.message, (_) => null);
  }

  Future<bool> deleteAccount({required String password}) async {
    emit(UserLoading());
    final result = await userRepository.deleteAccount(password: password);
    if (isClosed) return false;
    return await result.match(
      (failure) {
        emit(UserFailure(message: failure.message));
        return false;
      },
      (_) {
        emit(UserInitial());
        return true;
      },
    );
  }

  void reset() {
    _fetchedAt = null;
    emit(UserInitial());
  }
}
