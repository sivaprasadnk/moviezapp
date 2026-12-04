import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkStatus { onLine, offline }

class NetworkStatusService {
  static StreamController<NetworkStatus> networkStatusController =
      StreamController<NetworkStatus>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  NetworkStatusService() {
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      networkStatusController.add(getNetworkStatus(results));
    });
  }

  static NetworkStatus getNetworkStatus(List<ConnectivityResult> results) {
    final isOffline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    return isOffline ? NetworkStatus.offline : NetworkStatus.onLine;
  }

  void dispose() {
    _subscription?.cancel();
    networkStatusController.close();
  }
}
