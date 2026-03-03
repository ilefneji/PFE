import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class NetworkConnectivity {
  static StreamController<bool> connectivityController = StreamController<bool>.broadcast();

  static bool _isListenerInitialized = false;
  static int connectionChangeCount = 0;
  static bool _wasConnected = false;

  static Future<bool> isNetworkAvailable() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    bool isConnected = (connectivityResult != ConnectivityResult.none);

    connectivityController.add(isConnected);

    return isConnected;
  }

  static void initConnectivityListener() {
    if (!_isListenerInitialized) {
      _isListenerInitialized = true;
      Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
        bool isConnected = (result != ConnectivityResult.none);
        connectivityController.add(isConnected);
        if (_wasConnected) {
          // Disconnected after being connected
          connectionChangeCount++;
          if (connectionChangeCount > 1) {
            // First or later disconnection
            _runDisconnectedOperations();
          }
        } else if (!_wasConnected) {
          // Connected after being disconnected
          connectionChangeCount++;
          if (connectionChangeCount > 1) {
            // First or later reconnection
            _runConnectedOperations();
          }
        }
        _wasConnected = isConnected;
      });
    }
  }

  static void _runConnectedOperations() async {
    await 2.delay();
    Get.snackbar("Connection restored!", 'Data loaded from network');
  }

  static void _runDisconnectedOperations() async {
    await 2.delay();
    Get.snackbar("Connection lost!", 'Data loaded from memory');
  }
}
