import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:short_navigation/short_navigation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:yes_sir/cubits/make_order/make_order_cuibt.dart';
import 'package:yes_sir/layout/worker_orders/accepted_one_order_details.dart';
import 'package:yes_sir/layout/worker_orders/available_one_order_details.dart';
import 'package:yes_sir/provider/cart_provider.dart';
import 'package:yes_sir/services/floating_action_provider.dart';
import 'package:yes_sir/services/login_controller.dart';
import 'package:yes_sir/shared/shared/Network/cache_helper.dart';
import 'package:yes_sir/shared/shared/Network/firebase_notifications.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import 'package:yes_sir/shared/shared/theme_data.dart';
import 'package:yes_sir/yes_sir_app.dart';
import 'cubits/accept_reject_product_client/accept_or_reject_product.dart';
import 'cubits/all_products_cubit/all_products_cubit.dart';
import 'cubits/approve_order_worker/approve_order_worker_cubit.dart';
import 'cubits/auth_cubit/auth_cubit.dart';
import 'cubits/banners_cubit/banners_cubit.dart';
import 'cubits/cancel_order_cubit/cancel_order_cubit.dart';
import 'cubits/cart_cubit/cart_cubit.dart';
import 'cubits/finish_order_cuibt/finish_order_cuibt.dart';
import 'cubits/get_categories_cubit/get_categories_cubit.dart';
import 'cubits/get_one_product_cubit/get_one_product_cubit.dart';
import 'cubits/get_sub_categories_cubit/get_sub_categories_cubit.dart';
import 'cubits/get_sub_products_cubit/get_sub_products_cubit.dart';
import 'cubits/lang_cubit/lang_cubit.dart';
import 'cubits/notis_cubit/notis_cubit.dart';
import 'cubits/notis_cubit/notis_cubit_worker.dart';
import 'cubits/orders_cubit/orders_cubit.dart';
import 'cubits/pay_online_cubit/pay_online_cubit.dart';
import 'cubits/products_cubit/products_cubit.dart';
import 'cubits/profile_cubit/profile_cubit.dart';
import 'cubits/request_product_worker/request_product_cubit.dart';
import 'cubits/search_cubit/search_cubit.dart';
import 'cubits/theme_cubit/theme_cubit.dart';
import 'layout/home/widgets/sub_categories_grid.dart';
import 'layout/orders/order_detail_screen.dart';
import 'layout/product_screen/product_screen.dart';
import 'layout/root_view.dart';
import 'layout/splash/splash_screen.dart';
import 'models/enums/theme_state.dart';
import 'models/one_service_model.dart';
import 'shared/shared/helper/quantity_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Request permission
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  await CacheHelper.init();
  await Hive.initFlutter();
  Hive.registerAdapter(ServiceModelAdapter());
  Hive.registerAdapter(ServiceDataAdapter());
  Hive.registerAdapter(CityAdapter());
  Hive.registerAdapter(PivotAdapter());
  await Hive.openBox('cartBox');
  sharedPreferences = await SharedPreferences.getInstance();
  token = sharedPreferences!.getString("token");
  String? deviceToken = sharedPreferences!.getString("device_token");
  language =sharedPreferences!.getString("langCode");
  city_id = sharedPreferences!.getInt("city_id");
  country_id = sharedPreferences!.getInt("country_id");
  worker = sharedPreferences!.getBool("worker");
  client = sharedPreferences!.getBool("client");
  currency = sharedPreferences!.getString("currency");
  companyName = sharedPreferences!.getString("company_name");
  is_company = sharedPreferences!.getString("is_company");
  if(kDebugMode){
    log("token===>>$token");
    log("deviceToken===>>$deviceToken");
    log("city_id===>>$city_id");
    log("country_id===>>$country_id");
    log("Worker===>>$worker");
    log("Client===>>$client");
    log("currency===>>$currency");
    log("language===>>$language");
    log("companyName===>>$companyName");
    log("is_company===>>$is_company");
  }

  final firebaseNotifications = FirebaseNotifications();
  firebaseNotifications.initNotifications();
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(BlocProvider(
      create: (_) => LangCubit(), child: Phoenix(child: const YesSirApp())));
}



// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   print("Handling a background message: ${message.messageId}");
// }
