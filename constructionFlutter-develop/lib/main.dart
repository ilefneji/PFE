import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'app/config/config.dart';
import 'app/core/core.dart';
import 'app/core/services/deep_link.dart';
import 'app/core/services/firebase_messaging_service.dart';
import 'app/features/konnetpayment/presentation/pages/konnect_payment_example.dart';
import 'app/features/notification/presentation/manager/controller/notification_controller.dart';
import 'app/features/reserves/presentation/widgets/web_pdf_viewer.dart';
import 'firebase_options.dart';

/// Background message handler (must be a top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase for background handling
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Handle background message
  debugPrint('Handling a background message: ${message.messageId}');
  debugPrint('Background message data: ${message.data}');

  // Show notification when app is closed
  // We need to initialize the FlutterLocalNotificationsPlugin here
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Create notification channel for Android
  if (!kIsWeb && Platform.isAndroid) {
    // Request notification permission using permission_handler
    PermissionStatus status = await Permission.notification.status;

    if (status.isDenied) {
      // Request the permission
      status = await Permission.notification.request();
      debugPrint('Background handler: Android notification permission status: ${status.toString()}');
    }

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'zetabox_channel',
      'ZetaBox Notifications',
      description: 'Notifications from ZetaBox Construction',
      importance: Importance.max,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Also request permission through flutter_local_notifications

  }

  // Android initialization settings
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  // Initialize settings
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  // Initialize plugin
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Android notification details
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
  AndroidNotificationDetails(
    'zetabox_channel',
    'ZetaBox Notifications',
    channelDescription: 'Notifications from ZetaBox Construction',
    importance: Importance.max,
    priority: Priority.high,
    showWhen: true,
    enableLights: true,
    enableVibration: true,
    playSound: true,
  );

  // Notification details (Android focused)
  const NotificationDetails platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
  );

  // Show notification
  await flutterLocalNotificationsPlugin.show(
    message.hashCode,
    message.notification?.title ?? 'New Notification',
    message.notification?.body ?? '',
    platformChannelSpecifics,
    payload: message.data.toString(),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Désactiver le mode paysage (landscape) - forcer l'orientation portrait uniquement
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase early for background message handling
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await initServices();
  runApp(const MyApp());
  DeepLinkHandler.initDeepLinkListener();
}

Future<void> initServices() async {
  final logger = Logger();
  logger.w('starting services ...');

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize other services
  await initSingletons();
  await Hive.initFlutter();
  await injector<HiveHelper>().initHiveBoxes();

  // Initialize Firebase Messaging Service
  if (injector<HiveHelper>().getToken() != null) {

    Get.put(NotificationController());

    // Initialize Firebase Messaging Service
    try {
      final messagingService = FirebaseMessagingService();
      await messagingService.initialize();

      // Get current user and update FCM token if available
      final currentUser = injector<HiveHelper>().getUser();
      if (currentUser != null && currentUser.id != null) {
        final fcmToken = await messagingService.getToken();
        if (fcmToken != null) {
          await messagingService.updateUserToken(fcmToken, currentUser.id!);
        }
      }
    } catch (e) {
      logger.e('Error initializing Firebase Messaging: $e');
    }
  }

  timeago.setLocaleMessages('fr', timeago.FrMessages()); // Add french messages

  Future.delayed(Duration.zero, () {
    NetworkConnectivity.initConnectivityListener();
  });
  logger.d('All services started...');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'PI Project',
    debugShowCheckedModeBanner: false,
    initialRoute: AppPages.INITIAL,
    //home: KonnectPaymentExample(), // Example order ID
    getPages: AppPages.routes,
    translations: Languages(),
    locale: const Locale('fr', 'FR'),
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryColor),
      useMaterial3: true,
    ),
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [
      Locale('fr', 'FR'),
      Locale('en', 'US'),
    ],
  );
}
