import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_translator_test/core/network/network_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_cubit.dart';
import 'package:smart_translator_test/core/network/server_health_service.dart';
import 'package:smart_translator_test/core/storage/secure_storage_service.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/locale_cubit.dart';
import 'package:smart_translator_test/features/setting/presentation/controller/theme_cubit.dart';

class _MockConnectivity extends Mock implements Connectivity;

class _MockSecureStorageService extends Mock implements SecureStorageService;

class _PendingServerHealthService implements ServerHealthService {
  final result = Completer<bool>();
  bool requestStarted = false;

  @override
  Future<bool> isServerAlive({CancelToken? cancelToken}) {
    requestStarted = true;
    return result.future;
  }

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('locale load does not emit after the cubit is closed', () async {
    final storage = _MockSecureStorageService();
    final savedLocale = Completer<String?>();
    when(storage.getLocale).thenAnswer((_) => savedLocale.future);
    final cubit = LocaleCubit(storageService: storage);

    await cubit.close();
    savedLocale.complete('ar');
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.locale, const Locale('en'));
  });

  test('theme load does not emit after the cubit is closed', () async {
    final storage = _MockSecureStorageService();
    final savedTheme = Completer<String?>();
    when(storage.getThemeMode).thenAnswer((_) => savedTheme.future);
    final cubit = ThemeCubit(storageService: storage);

    await cubit.close();
    savedTheme.complete('dark');
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.themeMode, ThemeMode.light);
  });

  test('connectivity result after close does not emit or subscribe', () async {
    final connectivity = _MockConnectivity();
    final result = Completer<List<ConnectivityResult>>();
    when(connectivity.checkConnectivity).thenAnswer((_) => result.future);
    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => const Stream<List<ConnectivityResult>>.empty());
    final cubit = NetworkCubit(connectivity: connectivity);

    await cubit.close();
    result.complete([ConnectivityResult.wifi]);
    await Future<void>.delayed(Duration.zero);

    verifyNever(() => connectivity.onConnectivityChanged);
  });

  test('connectivity error after close does not emit or subscribe', () async {
    final connectivity = _MockConnectivity();
    final result = Completer<List<ConnectivityResult>>();
    when(connectivity.checkConnectivity).thenAnswer((_) => result.future);
    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => const Stream<List<ConnectivityResult>>.empty());
    final cubit = NetworkCubit(connectivity: connectivity);

    await cubit.close();
    result.completeError(StateError('connectivity unavailable'));
    await Future<void>.delayed(Duration.zero);

    verifyNever(() => connectivity.onConnectivityChanged);
  });

  test('server health result after close does not emit', () async {
    final service = _PendingServerHealthService();
    final cubit = ServerHealthCubit(service: service);
    expect(service.requestStarted, isTrue);

    await cubit.close();
    service.result.complete(true);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, isA<ServerWakingUp>());
  });
}
