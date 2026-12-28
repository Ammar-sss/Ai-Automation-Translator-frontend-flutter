import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'network_cubit.dart';
import 'server_health_service.dart';

part 'server_health_state.dart';

class ServerHealthCubit extends Cubit<ServerHealthState>
    with WidgetsBindingObserver {
  new({
    required this.service,
    this.networkCubit,
    this.wakeRetryInterval = const Duration(seconds: 10),
    this.wakeTimeout = const Duration(seconds: 90),
  }) : super(ServerWakingUp()) {
    WidgetsBinding.instance.addObserver(this);
    _listenToNetwork();
    _startHealthTimer();
    unawaited(wakeServer(force: true));
  }

  final ServerHealthService service;
  final NetworkCubit? networkCubit;
  final Duration wakeRetryInterval;
  final Duration wakeTimeout;

  StreamSubscription<NetworkState>? _networkSubscription;
  CancelToken? _cancelToken;
  Timer? _timer;

  /// Automatically check server health every 3 minutes.
  static const _checkInterval = Duration(minutes: 3);

  void _listenToNetwork() {
    final cubit = networkCubit;
    if (cubit == null) return;
    var wasOffline = cubit.state is NetworkDisconnected;
    _networkSubscription = cubit.stream.listen((s) {
      if (wasOffline && s is NetworkConnected) {
        unawaited(wakeServer(force: true));
      }
      wasOffline = s is NetworkDisconnected;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startHealthTimer();
      unawaited(wakeServer(force: true));
    } else if (state == AppLifecycleState.paused) {
      _stopHealthTimer();
    }
  }

  void _startHealthTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_checkInterval, (_) {
      unawaited(wakeServer());
    });
  }

  void _stopHealthTimer() {
    _timer?.cancel();
  }

  Future<void> wakeServer({bool force = false}) async {
    if (isClosed) return;
    if (state is ServerWakingUp && !force) return;

    // Cancel any previous hanging request
    _cancelToken?.cancel('New health check started');
    final cancelToken = _cancelToken = CancelToken();

    if (state is! ServerWakingUp) {
      emit(ServerWakingUp());
    }

    final stopwatch = Stopwatch()..start();
    while (!cancelToken.isCancelled && stopwatch.elapsed < wakeTimeout) {
      final isAlive = await service.isServerAlive(cancelToken: cancelToken);

      if (isClosed || cancelToken.isCancelled) return;

      if (isAlive) {
        emit(ServerAwake());
        return;
      }

      final remaining = wakeTimeout - stopwatch.elapsed;
      if (remaining <= Duration.zero) break;
      await Future<void>.delayed(
        remaining < wakeRetryInterval ? remaining : wakeRetryInterval,
      );
      if (isClosed || cancelToken.isCancelled) return;
    }

    if (!isClosed && !cancelToken.isCancelled) emit(ServerSleeping());
  }

  @override
  @disposeMethod
  Future<void> close() {
    unawaited(_networkSubscription?.cancel());
    _cancelToken?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _stopHealthTimer();
    return super.close();
  }
}
