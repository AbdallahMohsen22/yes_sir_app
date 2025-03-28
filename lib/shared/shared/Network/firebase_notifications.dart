import 'dart:developer';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:short_navigation/short_navigation.dart';
import 'package:yes_sir/shared/shared/constants.dart';


class FirebaseNotifications {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Add this callback
  Function(int?)? onOrderStatusChanged;

  // Add this to track if we're already handling a notification
  bool _isHandlingNotification = false;

  Future<void> initNotifications() async {
    // Request permissions
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get and store device token
    String? deviceToken = await _firebaseMessaging.getToken();
    if (deviceToken != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString("device_token", deviceToken);
      log("Device Token: $deviceToken");
    }

    // Initialize local notifications
    _initializeLocalNotifications();

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('Received a foreground message: ${message.data}');

      if (message.notification != null) {
        await _showNotification(message);
      }

      // Trigger refresh when notification is received
      _handleMessage(message, triggerRefresh: true);
    });

    await _handleBackgroundNotification();
  }

  void _initializeLocalNotifications() {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // Create a notification channel
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // Same as in AndroidManifest.xml
      'High Importance Notifications',
      importance: Importance.high,
    );


    const InitializationSettings initializationSettings =
    InitializationSettings(android: initializationSettingsAndroid);

    _flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Create the notification channel
    _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'high_importance_channel', // Same as in AndroidManifest.xml
      'High Importance Notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      //sound: RawResourceAndroidNotificationSound('notification_sound'), // Custom sound
    );

    const NotificationDetails notificationDetails = NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      message.notification?.title ?? "New Message",
      message.notification?.body ?? "You have received a message",
      notificationDetails,
    );
  }

  void _handleMessage(RemoteMessage? message, {bool triggerRefresh = false}) async {
    if (message == null || _isHandlingNotification) return;
    _isHandlingNotification = true;

    try {
      int? orderID = int.tryParse(message.data['order_id'] ?? '');
      String? orderStatus = message.data['order_status'] ?? '';

      log("Notification data - orderID: $orderID, orderStatus: $orderStatus");

      // Call the callback to refresh first
      if (onOrderStatusChanged != null && triggerRefresh) {
        onOrderStatusChanged!(orderID);
      }

      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Only navigate if we're not just refreshing
      if (!triggerRefresh) {
        if (orderID == null) {
          log("Invalid orderID, navigating to root_view");
          Go.toName("root_view");
          return;
        }

        if (worker == true) {
          if (orderStatus!.isEmpty || orderStatus == 'pending') {
            log("Navigating to available_order_details_page");
            prefs.setInt("order_id", orderID);
            Go.toName("available_order_details_page", arguments: orderID);
            return;
          } else if (orderStatus.isNotEmpty && orderStatus != 'pending') {
            log("Navigating to accepted_order_details_page");
            prefs.setInt("order_id", orderID);
            Go.toName("accepted_order_details_page", arguments: orderID);
            return;
          }
        }

        if (client == true) {
          log("Navigating to order_details_page");
          prefs.setInt("order_id", orderID);
          Go.toName("order_details_page", arguments: orderID);
          return;
        }

        log("Navigating to root_view");
        Go.toName("root_view");
      }
    } finally {
      _isHandlingNotification = false;
    }
  }

  Future<void> _handleBackgroundNotification() async {
    // Handle initial message (app opened from terminated state)
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // Handle when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _handleMessage(message);
    });
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized
  await Firebase.initializeApp();

  // Handle the message
  FirebaseNotifications()._handleMessage(message);
}
