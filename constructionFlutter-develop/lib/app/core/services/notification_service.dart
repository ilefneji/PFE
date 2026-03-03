import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service to handle local notifications (Android focused)
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  /// Singleton instance
  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  /// Method channel for communicating with native code
  static const platform = MethodChannel('com.zetabox.constructionflutter/notification');

  /// Initialize the notification service
  Future<void> initialize() async {
    // Create notification channel on Android using native code
    if (!kIsWeb && Platform.isAndroid) {
      await _createNotificationChannel();
    }

    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // Initialize settings (Android focused)
    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // Initialize plugin
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) {
        debugPrint('Notification clicked: ${notificationResponse.payload}');
        // Handle notification tap
        _handleNotificationTap(notificationResponse.payload);
      },
    );

    // Request permissions for Android (for Android 13 and above)
    await requestAndroidPermissions();
  }

  /// Create notification channel on Android using native code
  Future<void> _createNotificationChannel() async {
    try {
      await platform.invokeMethod('createNotificationChannel', {
        'channelId': 'zetabox_channel',
        'channelName': 'ZetaBox Notifications',
        'channelDescription': 'Notifications from ZetaBox Construction',
        'importance': 4, // IMPORTANCE_HIGH = 4
      });
      debugPrint('Notification channel created successfully');
    } on PlatformException catch (e) {
      debugPrint('Failed to create notification channel: ${e.message}');
    }
  }

  /// Show a notification with the given title and body
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String? imageUrl,
  }) async {
    // Android notification details
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
      'zetabox_channel',
      'ZetaBox Notifications',
      channelDescription: 'Notifications from ZetaBox Construction',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      styleInformation: imageUrl != null
          ? BigPictureStyleInformation(
        FilePathAndroidBitmap(imageUrl),
        largeIcon: FilePathAndroidBitmap(imageUrl),
        contentTitle: title,
        summaryText: body,
        hideExpandedLargeIcon: false,
      )
          : null,
      icon: '@mipmap/ic_launcher',
      enableLights: true,
      enableVibration: true,
      playSound: true,
    );

    // Notification details (Android only)
    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    // Show notification
    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }



  /// Handle notification tap
  void _handleNotificationTap(String? payload) {
    if (payload != null) {
      debugPrint('Notification payload: $payload');

      // Parse payload and navigate to appropriate screen
      try {
        final Map<String, dynamic> data = jsonDecode(payload);

        // Navigate based on notification type
        if (data.containsKey('type')) {
          switch (data['type']) {
            case 'event':
              Get.toNamed('/events', arguments: data);
              break;
            case 'document':
              Get.toNamed('/documents', arguments: data);
              break;
            case 'zone':
              Get.toNamed('/zones', arguments: data);
              break;
            default:
              Get.toNamed('/notifications');
          }
        } else {
          Get.toNamed('/notifications');
        }
      } catch (e) {
        debugPrint('Error parsing notification payload: $e');
        // Default navigation
        Get.toNamed('/notifications');
      }
    }
  }

  /// Request notification permissions for Android using permission_handler
  Future<bool> requestAndroidPermissions() async {
    if (!kIsWeb && Platform.isAndroid) {
      // Request notification permission using permission_handler
      PermissionStatus status = await Permission.notification.status;

      if (status.isDenied) {
        // Request the permission
        status = await Permission.notification.request();
        debugPrint('Android notification permission status: ${status.toString()}');
      }

      // Return true if permission is granted
      return status.isGranted;
    }
    return true;
  }

  /// Check Android notification permissions
  Future<bool> checkPermissions() async {
    if (!kIsWeb && Platform.isAndroid) {
      final bool? result = await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.areNotificationsEnabled();
      return result ?? false;
    }
    return true;
  }
}
