import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/features/user/data/models/update_user_profile_request.dart';
import 'package:smart_translator_test/features/user/data/models/user.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';
import 'package:smart_translator_test/features/user/domain/repositories/user_repository.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  new({required this.userRepository}) : super(UserInitial());

  final UserRepository userRepository;

  User _mapEntityToUser(UserEntity e) =>
      User(id: e.id, username: e.username, email: e.email, enabled: e.enabled);

  Future<void> getProfile({bool forceRefresh = false}) async {
    emit(UserLoading());
    try {
      final response = await userRepository.getProfile(
        forceRefresh: forceRefresh,
      );
      if (response.data != null) {
        emit(UserLoaded(user: _mapEntityToUser(response.data!)));
      } else {
        emit(UserFailure(message: response.message));
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(UserFailure(message: error));
    }
  }

  Future<String?> updateProfile(UpdateUserProfile updateUserProfile) async {
    final previousState = state;
    try {
      final response = await userRepository.updateProfile(
        username: updateUserProfile.username,
      );
      if (response.data != null) {
        emit(UserLoaded(user: _mapEntityToUser(response.data!)));
        return null;
      } else {
        final message = response.message.isNotEmpty
            ? response.message
            : 'Failed to update profile.';
        if (previousState is! UserLoaded) {
          emit(UserFailure(message: message));
        }
        return message;
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      if (previousState is! UserLoaded) {
        emit(UserFailure(message: error));
      }
      return error;
    }
  }

  Future<bool> deleteAccount() async {
    emit(UserLoading());
    try {
      await userRepository.deleteAccount();
      emit(UserInitial());
      return true;
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(UserFailure(message: error));
      return false;
    }
  }

  void reset() {
    emit(UserInitial());
  }
}
