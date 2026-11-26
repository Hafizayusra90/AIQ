import 'package:connectivity_plus/connectivity_plus.dart';

/// Contract for checking device network connectivity state.
abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
  Future<String> get connectionTypeDescription;
}

/// Implementation using `connectivity_plus` to monitor connection state locally.
class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfoImpl({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  @override
  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return _hasValidConnection(results);
  }

  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(_hasValidConnection);
  }

  @override
  Future<String> get connectionTypeDescription async {
    final results = await _connectivity.checkConnectivity();
    if (results.contains(ConnectivityResult.wifi)) {
      return 'Wi-Fi Network';
    } else if (results.contains(ConnectivityResult.mobile)) {
      return 'Cellular Data';
    } else if (results.contains(ConnectivityResult.ethernet)) {
      return 'Ethernet Connection';
    } else if (results.contains(ConnectivityResult.none) || results.isEmpty) {
      return 'Offline (Air-Gapped Local Mode)';
    }
    return 'Local Network';
  }

  bool _hasValidConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    // If only none is present, device is offline
    if (results.length == 1 && results.first == ConnectivityResult.none) {
      return false;
    }
    return results.any((r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet ||
        r == ConnectivityResult.vpn);
  }
}
