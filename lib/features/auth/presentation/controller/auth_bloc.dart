import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/auth/data/models/login_request.dart';
import 'package:smart_translator_test/features/auth/data/models/refresh_token_request.dart';
import 'package:smart_translator_test/features/auth/data/models/register_request.dart';
import 'package:smart_translator_test/features/auth/data/models/resend_code_request.dart';
import 'package:smart_translator_test/features/auth/data/models/verify_code_request.dart';
import 'package:smart_translator_test/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_translator_test/features/user/data/models/user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  new({required this.authRepository, required this.storageService})
    : super(AuthInitial()) {
    on<AuthCheckRequested>(_authCheckRequested);
    on<AuthLoginRequested>(_authLoginRequested);
    on<AuthRegisterRequested>(_authRegisterRequested);
    on<AuthVerifyCodeRequested>(_authVerifyCodeRequested);
    on<AuthResendCodeRequested>(_authResendCodeRequested);
    on<AuthLogoutRequested>(_authLogoutRequested);
    on<AuthDeleteMyAccountRequested>(_authDeleteMyAccountRequested);
    on<AuthSessionExpired>(_authSessionExpired);
    on<AuthRefreshTokenRequested>(_authRefreshTokenRequested);
  }

  final AuthRepository authRepository;
  final SecureStorageService storageService;

  Future<void> _clearCachedUserBeforeSwitch() async {
    try {
      await storageService.clearUser();
    } catch (e, st) {
      AppLogger.error('AuthBloc.clearUser on account switch', e, st);
      try {
        await storageService.clearToken();
      } catch (cleanupError, cleanupStack) {
        AppLogger.error(
          'AuthBloc.clearToken after profile cleanup failure',
          cleanupError,
          cleanupStack,
        );
      }
      try {
        await storageService.clearLastUserId();
      } catch (cleanupError, cleanupStack) {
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
      final response = await authRepository.login(
        LoginRequest(email: event.email, password: event.password),
      );
      if (response.user != null) {
        final lastUserId = await storageService.getLastUserId();
        if (lastUserId != null && lastUserId != response.user!.id) {
          await _clearCachedUserBeforeSwitch();
        }
        await storageService.saveLastUserId(response.user!.id);
        await storageService.saveUserJson(jsonEncode(response.user!.toJson()));
      }
      emit(AuthAuthenticated(user: response.user));
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(AuthFailure(message: error));
    }
  }

  Future<void> _authRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await authRepository.register(
        RegisterRequest(
          username: event.username,
          email: event.email,
          password: event.password,
        ),
      );
      emit(AuthCodeRequired(email: event.email));
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(AuthFailure(message: error));
    }
  }

  Future<void> _authVerifyCodeRequested(
    AuthVerifyCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await authRepository.verifyCode(
        VerifyCodeRequest(email: event.email, code: event.code),
      );
      emit(AuthVerificationSuccess());
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(AuthFailure(message: error));
    }
  }

  Future<void> _authResendCodeRequested(
    AuthResendCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await authRepository.resendCode(ResendCodeRequest(email: event.email));
      emit(AuthCodeResent());
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(AuthFailure(message: error));
    }
  }

  Future<void> _authLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLogoutLoading());
    try {
      final refreshToken = await storageService.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await authRepository.logout(
          RefreshTokenRequest(refreshToken: refreshToken),
        );
      }
    } catch (e, st) {
      AppLogger.warning(
        'AuthBloc._authLogoutRequested network logout failed',
        e,
        st,
      );
    } finally {
      await storageService.clearToken();
      await storageService.clearLastUserId();
      try {
        await authRepository.clearLocalData();
      } catch (e, st) {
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
    try {
      await authRepository.deleteMyAccount();
      emit(AuthUnAuthenticated());
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      final user = switch (previousState) {
        AuthAuthenticated(:final user) => user,
        AuthAccountDeletionFailure(:final user) => user,
        _ => null,
      };
      emit(AuthAccountDeletionFailure(message: error, user: user));
    }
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
    try {
      final refreshToken = await storageService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await storageService.clearToken();
        emit(AuthUnAuthenticated());
        return;
      }
      final response = await authRepository.refreshToken(
        RefreshTokenRequest(refreshToken: refreshToken),
      );
      if (response.user != null) {
        final lastUserId = await storageService.getLastUserId();
        if (lastUserId != null && lastUserId != response.user!.id) {
          await _clearCachedUserBeforeSwitch();
        }
        await storageService.saveLastUserId(response.user!.id);
        await storageService.saveUserJson(jsonEncode(response.user!.toJson()));
      }
      emit(AuthAuthenticated(user: response.user));
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      emit(AuthFailure(message: error));
      await storageService.clearToken();
      emit(AuthUnAuthenticated());
    }
  }
}
