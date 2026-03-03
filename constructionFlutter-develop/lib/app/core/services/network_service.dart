import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Service to check network connectivity
class NetworkService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  
  /// Check if the device is connected to the internet
  Future<bool> isConnected() async {
    try {
      // Check connectivity status
      final connectivityResult = await _connectivity.checkConnectivity();
      
      // If no connectivity, return false immediately
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }
      
      // Try to actually connect to a reliable host to confirm internet access
      try {
        final result = await InternetAddress.lookup('google.com');
        return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      } on SocketException catch (_) {
        return false;
      }
    } catch (e) {
      return false;
    }
  }
  
  /// Initialize the service
  Future<NetworkService> init() async {
    return this;
  }
}
