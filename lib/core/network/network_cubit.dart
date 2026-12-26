import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';

part 'network_state.dart';

class NetworkCubit extends Cubit<NetworkState> {
  new({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity(),
      super(const NetworkInitial()) {
    unawaited(_initConnectivity());
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool get isConnected => state.isConnected;

  Future<void> _initConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (isClosed) return;
      _updateConnectionState(results);
    } on Object catch (e, st) {
      if (isClosed) return;
      AppLogger.warning('NetworkCubit._initConnectivity failed', e, st);
      emit(const NetworkConnected([ConnectivityResult.mobile]));
    }

    if (isClosed) return;
    _subscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionState,
    );
  }

  void _updateConnectionState(List<ConnectivityResult> results) {
    if (isClosed) return;
    if (results.contains(ConnectivityResult.none) || results.isEmpty) {
      emit(const NetworkDisconnected());
    } else {
      emit(NetworkConnected(results));
    }
  }

  @override
  @disposeMethod
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
