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
import 'package:yes_sir/services/rates_repository.dart';
import 'package:yes_sir/shared/shared/Network/cache_helper.dart';
import 'package:yes_sir/shared/shared/Network/firebase_notifications.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import 'package:yes_sir/shared/shared/theme_data.dart';
import 'cubits/accept_reject_product_client/accept_or_reject_product.dart';
import 'cubits/address_cubit/address_cubit.dart';
import 'cubits/all_products_cubit/all_products_cubit.dart';
import 'cubits/approve_order_worker/approve_order_worker_cubit.dart';
import 'cubits/auth_cubit/auth_cubit.dart';
import 'cubits/banners_cubit/banners_cubit.dart';
import 'cubits/cancel_order_cubit/cancel_order_cubit.dart';
import 'cubits/cart_cubit/cart_cubit.dart';
import 'cubits/chat_cubit/chat_cubit.dart';
import 'cubits/favorites_cubit/favorites_cubit.dart';
import 'cubits/finish_order_cuibt/finish_order_cuibt.dart';
import 'cubits/get_categories_cubit/get_categories_cubit.dart';
import 'cubits/get_one_product_cubit/get_one_product_cubit.dart';
import 'cubits/get_popular_deals_cubit/get_popular_deals_cubit.dart';
import 'cubits/get_sub_categories_cubit/get_sub_categories_cubit.dart';
import 'cubits/get_sub_products_cubit/get_sub_products_cubit.dart';
import 'cubits/lang_cubit/lang_cubit.dart';
import 'cubits/notis_cubit/notis_cubit.dart';
import 'cubits/notis_cubit/notis_cubit_worker.dart';
import 'cubits/orders_cubit/orders_cubit.dart';
import 'cubits/pay_online_cubit/pay_online_cubit.dart';
import 'cubits/products_cubit/products_cubit.dart';
import 'cubits/profile_cubit/profile_cubit.dart';
import 'cubits/rates_cubit_client/rates_cubit_client.dart';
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
  worker=sharedPreferences!.getBool("worker");
  client=sharedPreferences!.getBool("client");
  currency=sharedPreferences!.getString("currency");
  if(kDebugMode){
    log("token===>>$token");
    log("deviceToken===>>$deviceToken");
    log("city_id===>>$city_id");
    log("country_id===>>$country_id");
    log("Worker===>>$worker");
    log("Client===>>$client");
    log("currency===>>$currency");
    log("language===>>$language");
  }

  final firebaseNotifications = FirebaseNotifications();
  firebaseNotifications.initNotifications();
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(BlocProvider(
      create: (_) => LangCubit(), child: Phoenix(child: const MyApp())));
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(428, 926),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => QuantityProvider()),
          ChangeNotifierProvider(create: (context) => ButtonPositionProvider()),
          ChangeNotifierProvider(create: (context) => LoginController()),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => GetCategoriesCubit()),
            BlocProvider(create: (context) => AuthCubit()),
            BlocProvider(create: (context) => GetPopularDealsCubit()),
            BlocProvider(create: (context) => ProductsCubit()),
            BlocProvider(create: (context) => GetSubCategoriesCubit()),
            BlocProvider(create: (context) => GetSubProductsCubit()),
            BlocProvider(create: (context) => AllProductsCubit()),
            BlocProvider(create: (context) => SearchCubit()),
            BlocProvider(create: (context) => GetOneProductCubit()),
            BlocProvider(create: (context) => CartCubit()..loadCartFromStorage()),
            BlocProvider(create: (context) => ProfileCubit()),
            BlocProvider(create: (context) => AddressCubit()),
            BlocProvider(create: (context) => BannersCubit()),
            BlocProvider(create: (context) => OrdersCubit()),
            BlocProvider(create: (context) => FinishOrderCubit(Dio())),
            BlocProvider(create: (context) => PayOnlineCubit(Dio())),
            BlocProvider(create: (context) => CancelOrderCubit(Dio())),
            BlocProvider(create: (context) => ApproveOrderWorkerCubit(Dio())),
            BlocProvider(create: (context) => AcceptOrRejectProductCubit(Dio())),
            BlocProvider(create: (context) => RequestProductCubit(Dio())),
            BlocProvider(create: (context) => OrderCubit(Dio())),
            BlocProvider(create: (context) => RatesCubitClient(repository: RatesRepository(dio: Dio()),)..fetchInitialRates()),
            BlocProvider(create: (context) => ChatCubit()),
            BlocProvider(create: (context) => NotisCubit()),
            BlocProvider(create: (context) => NotisCubitWorker()),
            BlocProvider(create: (context) => ThemeCubit()..changeTheme(ThemeStat.Initial)),
          ],
          child: BlocBuilder<ThemeCubit, ThemeState>(builder: (context, state) {
            final theme =
            state is AppDarkTheme ? DarkTheme.theme : LightTheme.theme;

            return BlocBuilder<LangCubit, Locale>(
              builder: (context, locale) {
                return MaterialApp(
                  navigatorKey: Go.navigatorKey,
                  routes: {
                    "root_view": (context) => const RootView(),
                    "sub_categories_page": (context) => const SubCategoriesGrid(),
                    "product_details_page": (context) => const ProductScreen(),
                    "order_details_page": (context) => const OrderDetailScreen(),
                    "available_order_details_page": (context) => const AvailableOrderDetailScreen(),
                    "accepted_order_details_page": (context) => const AcceptedOneOrderDetails(),
                  },
                  debugShowCheckedModeBanner: false,
                  theme: theme,
                  //home: token != null ? const SplashScreen() :const AuthContainer(),
                  home:  const SplashScreen(),
                  builder: EasyLoading.init(),
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: const [
                    Locale('ar', ''),
                    Locale('en', ''),
                  ],
                  locale: locale,
                );
              },
            );
          }),
        ),
      ),
    );
  }
}

// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   print("Handling a background message: ${message.messageId}");
// }
