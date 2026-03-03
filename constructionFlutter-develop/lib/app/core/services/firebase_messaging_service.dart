import 'dart:io';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../helpers/hive_helper.dart';
import '../../features/login/data/repositories/login_repo.dart';
import 'injector.dart';
import 'notification_service.dart';

/// Service to handle Firebase Cloud Messaging (FCM) functionality
class FirebaseMessagingService {
  static final FirebaseMessagingService _instance = FirebaseMessagingService._internal();

  /// Singleton instance
  factory FirebaseMessagingService() => _instance;

  FirebaseMessagingService._internal();

  /// Firebase Messaging instance
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  /// Initialize Firebase Cloud Messaging
  Future<void> initialize() async {
    // Initialize local notification service
    final notificationService = NotificationService();
    await notificationService.initialize();

    // Request permission for notifications on all platforms
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('Firebase messaging permission status: ${settings.authorizationStatus}');

    // Get FCM token
    String? token = await _firebaseMessaging.getToken();
    debugPrint('FCM Token: $token');

    // Handle token refresh
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM Token refreshed: $newToken');
      // Store token or send to your server
    });

    // Configure foreground message handling
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      debugPrint('Message data: ${message.data}');

      if (message.notification != null) {
        debugPrint('Message also contained a notification: ${message.notification}');

        // Show local notification when app is in foreground
        notificationService.showNotification(
          id: message.hashCode,
          title: message.notification?.title ?? 'New Notification',
          body: message.notification?.body ?? '',
          payload: jsonEncode(message.data),
        );
      }
    });

    // Handle notification when app is opened from terminated state
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        debugPrint('App opened from terminated state via notification');
        debugPrint('Initial message data: ${message.data}');

        // Handle the initial message (navigate to specific screen based on data)
        _handleMessage(message);
      }
    });

    // Handle notification when app is in background but not terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('App opened from background state via notification');
      debugPrint('Background message data: ${message.data}');

      // Handle the message (navigate to specific screen based on data)
      _handleMessage(message);
    });

    // Note: Background message handler is registered in main.dart
  }

  /// Handle message when app is opened from notification
  void _handleMessage(RemoteMessage message) {
    // Parse data and navigate to appropriate screen
    // This can be expanded based on your app's navigation needs
    try {
      final data = message.data;

      // Example: Navigate based on notification type
      if (data.containsKey('type')) {
        switch (data['type']) {
          case 'event':
            Get.toNamed('/events', arguments: data);
            break;
          case 'document':
            Get.toNamed('/documents', arguments: data);
            break;
          default:
            Get.toNamed('/notifications');
        }
      } else {
        Get.toNamed('/notifications');
      }
    } catch (e) {
      debugPrint('Error handling message: $e');
      // Default navigation
      Get.toNamed('/notifications');
    }
  }

  /// Get the FCM token for this device
  Future<String?> getToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      debugPrint('FCM Token: $token');
      return token;
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      return null;
    }
  }

  /// Update the user's FCM token on the server
  Future<bool> updateUserToken(String? token, int userId) async {
    if (token == null) return false;

    try {
      // Store token locally
      await injector<HiveHelper>().setFcmToken(token);

      // Send token to server using the repository
      final result = await injector<LoginRepoImpl>().updateDeviceToken(
        userId: userId,
        deviceToken: token,
      );

      return result.fold(
            (failure) {
          debugPrint('Failed to update device token: ${failure.message}');
          return false;
        },
            (success) => success,
      );
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
      return false;
    }
  }

  /// Delete the FCM token (e.g., on logout)
  Future<void> deleteToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      await injector<HiveHelper>().removeFcmToken();
      debugPrint('FCM token deleted');
    } catch (e) {
      debugPrint('Error deleting FCM token: $e');
    }
  }
}

// Background message handler is implemented in main.dart as a top-level function
