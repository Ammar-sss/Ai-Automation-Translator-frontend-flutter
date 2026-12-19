part of 'network_cubit.dart';

@immutable
sealed class NetworkState {
  const new({required this.isConnected});
  final bool isConnected;
}

class NetworkInitial extends NetworkState {
  const new() : super(isConnected: true);
}

class NetworkConnected extends NetworkState {
  const new(this.connectionTypes) : super(isConnected: true);
  final List<ConnectivityResult> connectionTypes;
}

class NetworkDisconnected extends NetworkState {
  const new() : super(isConnected: false);
}
