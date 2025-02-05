import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:short_navigation/short_navigation.dart';

import '../../../layout/chat/chat_screen.dart';
import '../constants.dart';


class FirebaseNotifications {
  final _firebaseMessaging = FirebaseMessaging.instance;

  void initNotications() async {
    // Request permissions
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Get token
    String? deviceToken = await _firebaseMessaging.getToken();
    // print("Device Token: $deviceToken");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("device_token", deviceToken!);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');

      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
      }
    });

    handelBackgroundNotification();
  }

  void handelMessage(
    RemoteMessage? message,
  ) async {
    if (message == null) return;

    // Safely parse categoryID, productID, and orderID
    int? categoryID = message.data['category_id'] != null
        ? int.tryParse(message.data['category_id'])
        : null;

    int? productID = message.data['product_id'] != null
        ? int.tryParse(message.data['product_id'])
        : null;

    int? orderID = message.data['order_id'] != null
        ? int.tryParse(message.data['order_id'])
        : null;

    print("categoryID: $categoryID, productID: $productID, orderID: $orderID");

    // Store IDs in sharedPreferences if not null
    if (categoryID != null) {
      sharedPreferences!.setInt("category_id", categoryID);
    }
    if (productID != null) {
      sharedPreferences!.setInt("product_id", productID);
    }
    if (orderID != null) {
      sharedPreferences!.setInt("order_id", orderID);
    }

    // Check conditions for navigating to ChatScreen
    if (message.notification?.title == "لديك رسالة جديدة") {
      Go.to(ChatScreen());

      print("chat screen");
      return;
    }

    // Navigate based on IDs with priority
    if (orderID != null) {
      Go.toName("order_details_page", arguments: orderID);
      print("order screen");

      return;
    }

    if (productID != null) {
      Go.toName("product_details_page", arguments: productID);
      print("product screen");

      return;
    }

    if (categoryID != null) {
      Go.toName("sub_categories_page", arguments: categoryID);
      print("cat screen");

      return;
    }

    // Default action if no IDs are found
    Go.toName("root_view");
    print("root view");
  }

  Future handelBackgroundNotification() async {
    FirebaseMessaging.instance.getInitialMessage().then(handelMessage);

    FirebaseMessaging.onMessageOpenedApp.listen(handelMessage);
    // then add onMessageOpenedApp to the initNotifications func above
  }
}
