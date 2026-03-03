import 'package:permission_handler/permission_handler.dart';

class PermissionManager {
  // Singleton pattern to ensure a single instance throughout the app
  static final PermissionManager _instance = PermissionManager._internal();

  factory PermissionManager() => _instance;

  PermissionManager._internal();

  // Method to request location permissions
  static Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  // Method to check if location permissions are granted
  static Future<bool> checkLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  // Method to handle permission logic on application startup
  static Future<void> handlePermissionsOnStartup() async {
    // Check if location permissions are granted
    final bool locationPermissionGranted = await checkLocationPermission();

    // If location permissions are not granted, request them
    if (!locationPermissionGranted) {
      final bool locationPermissionRequested = await requestLocationPermission();

      // Handle the case where location permission is denied
      if (!locationPermissionRequested) {
        // Permission is denied, handle it accordingly
        // You might want to show a dialog explaining the necessity of the permission
        // or provide an option to go to app settings to enable the permission manually
      }
    }

    // You can add similar logic for other permissions as needed
  }
}
