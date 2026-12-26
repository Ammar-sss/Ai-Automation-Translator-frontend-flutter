import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_failure.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/user/domain/entities/user_entity.dart';

part 'auth_event.dart';
part 'auth_state.dart';

@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  new({required this.authRepository, required this.storageService})
    : super(AuthInitial()) {
    on<AuthCheckRequested>(_authCheckRequested);
    on<AuthLoginRequested>(_authLoginRequested);
    on<AuthRegisterRequested>(_authRegisterRequested);
    on<AuthVerifyCodeRequested>(_authVerifyCodeRequested);
    on<AuthResendCodeRequested>(_authResendCodeRequested);
    on<AuthPasswordResetRequested>(_authPasswordResetRequested);
    on<AuthPasswordResetConfirmed>(_authPasswordResetConfirmed);
    on<AuthLogoutRequested>(_authLogoutRequested);
    on<AuthDeleteMyAccountRequested>(_authDeleteMyAccountRequested);
    on<AuthSessionExpired>(_authSessionExpired);
    on<AuthRefreshTokenRequested>(_authRefreshTokenRequested);
  }

  final AuthRepository authRepository;
  final SecureStorageService storageService;

  @disposeMethod
  Future<void> dispose() => close();

  String _encodeUserEntity(UserEntity user) => jsonEncode({
    'id': user.id,
    'username': user.username,
    'email': user.email,
    'enabled': user.enabled,
  });

  Future<void> _clearCachedUserBeforeSwitch() async {
    try {
      await storageService.clearUser();
    } on Object catch (e, st) {
      AppLogger.error('AuthBloc.clearUser on account switch', e, st);
      try {
        await storageService.clearToken();
      } on Object catch (cleanupError, cleanupStack) {
        AppLogger.error(
          'AuthBloc.clearToken after profile cleanup failure',
          cleanupError,
          cleanupStack,
        );
      }
      try {
        await storageService.clearLastUserId();
      } on Object catch (cleanupError, cleanupStack) {
        AppLogger.error(
          'AuthBloc.clearLastUserId after profile cleanup failure',
          cleanupError,
          cleanupStack,
        );
      }
      rethrow;
    }
  }

  Future<void> _authCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final hasToken = await storageService.hasAccessToken();
    if (hasToken) {
      emit(AuthAuthenticated(user: null));
    } else {
      emit(AuthUnAuthenticated());
    }
  }

  Future<void> _authLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result = await authRepository.login(
        email: event.email,
        password: event.password,
      );
      await result.match<Future<void>>(
        (failure) async => emit(AuthFailure(message: failure.message)),
        (response) async {
          if (response.user != null) {
            final lastUserId = await storageService.getLastUserId();
            if (lastUserId != null && lastUserId != response.user!.id) {
              await _clearCachedUserBeforeSwitch();
            }
            await storageService.saveLastUserId(response.user!.id);
            await storageService.saveUserJson(
              _encodeUserEntity(response.user!),
            );
          }
          emit(AuthAuthenticated(user: response.user));
        },
      );
    } on Object catch (error) {
      emit(AuthFailure(message: AppFailure.fromError(error).message));
    }
  }

  Future<void> _authRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.register(
      username: event.username,
      email: event.email,
      password: event.password,
    );
    result.match(
      (failure) => emit(AuthFailure(message: failure.message)),
      (_) =>
          emit(AuthCodeRequired(email: event.email, password: event.password)),
    );
  }

  Future<void> _authVerifyCodeRequested(
    AuthVerifyCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.verifyCode(
      email: event.email,
      code: event.code,
      password: event.password,
    );
    result.match(
      (failure) => emit(AuthFailure(message: failure.message)),
      (_) => emit(AuthVerificationSuccess()),
    );
  }

  Future<void> _authResendCodeRequested(
    AuthResendCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.resendCode(email: event.email);
    result.match(
      (failure) => emit(AuthFailure(message: failure.message)),
      (_) => emit(AuthCodeResent()),
    );
  }

  Future<void> _authPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.requestPasswordReset(
      email: event.email,
    );
    result.match(
      (failure) => emit(AuthFailure(message: failure.message)),
      (_) => emit(AuthPasswordResetCodeSent(email: event.email)),
    );
  }

  Future<void> _authPasswordResetConfirmed(
    AuthPasswordResetConfirmed event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await authRepository.resetPassword(
      email: event.email,
      code: event.code,
      newPassword: event.newPassword,
    );
    result.match(
      (failure) => emit(AuthFailure(message: failure.message)),
      (_) => emit(AuthPasswordResetSuccess()),
    );
  }

  Future<void> _authLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLogoutLoading());
    try {
      final refreshToken = await storageService.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        final logoutResult = await authRepository.logout(
          refreshToken: refreshToken,
        );
        logoutResult.match(
          (failure) => AppLogger.warning(
            'AuthBloc._authLogoutRequested failed',
            failure,
          ),
          (_) {},
        );
      }
    } on Object catch (e, st) {
      AppLogger.warning(
        'AuthBloc._authLogoutRequested network logout failed',
        e,
        st,
      );
    } finally {
      await storageService.clearToken();
      await storageService.clearLastUserId();
      try {
        final clearResult = await authRepository.clearLocalData();
        clearResult.match(
          (failure) => AppLogger.error(
            'AuthBloc.clearLocalData on logout',
            failure,
            StackTrace.current,
          ),
          (_) {},
        );
      } on Object catch (e, st) {
        AppLogger.error('AuthBloc.clearLocalData on logout', e, st);
      }
      emit(AuthUnAuthenticated());
    }
  }

  Future<void> _authDeleteMyAccountRequested(
    AuthDeleteMyAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    final previousState = state;
    final result = await authRepository.deleteMyAccount(
      password: event.password,
    );
    result.match((failure) {
      final user = switch (previousState) {
        AuthAuthenticated(:final user) => user,
        AuthAccountDeletionFailure(:final user) => user,
        _ => null,
      };
      emit(AuthAccountDeletionFailure(message: failure.message, user: user));
    }, (_) => emit(AuthUnAuthenticated()));
  }

  Future<void> _authSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    await storageService.clearToken();
    emit(AuthUnAuthenticated());
  }

  Future<void> _authRefreshTokenRequested(
    AuthRefreshTokenRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final refreshToken = await storageService.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await storageService.clearToken();
      emit(AuthUnAuthenticated());
      return;
    }
    final result = await authRepository.refreshToken(
      refreshToken: refreshToken,
    );
    await result.match<Future<void>>(
      (failure) async {
        emit(AuthFailure(message: failure.message));
        await storageService.clearToken();
        emit(AuthUnAuthenticated());
      },
      (response) async {
        if (response.user != null) {
          final lastUserId = await storageService.getLastUserId();
          if (lastUserId != null && lastUserId != response.user!.id) {
            await _clearCachedUserBeforeSwitch();
          }
          await storageService.saveLastUserId(response.user!.id);
          await storageService.saveUserJson(_encodeUserEntity(response.user!));
        }
        emit(AuthAuthenticated(user: response.user));
      },
    );
  }
}
