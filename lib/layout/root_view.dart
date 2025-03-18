import 'dart:developer';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yes_sir/layout/profile_and_settings/settings_and_profile_screen.dart';
import 'package:yes_sir/layout/worker_orders/accepted_all_orders.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../shared/shared/assets.dart';
import '../shared/shared/components/components.dart';
import 'worker_orders/available_orders.dart';
import 'cart/cart_screen.dart';
import 'home/home.dart';
import 'notifications_screen/notifications_screen.dart';
import 'orders/orders_screen.dart';

class RootView extends StatefulWidget {
  const RootView({super.key});

  @override
  State<RootView> createState() => _RootViewState();
}

class _RootViewState extends State<RootView> {
  final _pageController = PageController(initialPage: 2);
  int currentScreen = 2; // Default to the Home screen

  @override
  void initState() {
    super.initState();
    // Initialize the screens list based on the user role (worker or client)
    if (worker == true) {
      screens = [
        const AcceptedAllOrders(),
        const NotificationsScreen(),
        const AvailableOrders(),
        const SettingsAndProfileScreen(),
      ];
    } else {
      screens = [
        const CartScreen(),
        const NotificationsScreen(),
        const HomePage(),
        const OrdersScreen(),
        const SettingsAndProfileScreen(),
      ];
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// List of screens to display in the PageView
  late List<Widget> screens;

  /// List of icons for the CurvedNavigationBar
  List<Widget> get _icons {
    if (worker == true) {
      // Icons for worker (4 items)
      return [
        Image.asset(
          AppAssets.acceptedOrders,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
        SvgPicture.asset(
          AppAssets.notification,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
        SvgPicture.asset(
          AppAssets.home,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
        Image.asset(
          AppAssets.setting,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
      ];
    } else {
      // Icons for client (5 items)
      return [
        SvgPicture.asset(
          AppAssets.cart,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
        SvgPicture.asset(
          AppAssets.notification,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
        SvgPicture.asset(
          AppAssets.home,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
        Image.asset(
          AppAssets.reservation,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
        Image.asset(
          AppAssets.setting,
          height: 30,
          width: 30,
          color: Colors.white,
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: screens,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        color: worker == true ? kMainColorWorker : kMainColor, // Background color of the navigation bar
        buttonBackgroundColor: worker == true ? kMainColorWorker : kMainColor, // Color of the selected button
        backgroundColor: Colors.transparent, // Transparent background
        index: currentScreen, // Current selected index
        height: kBottomNavigationBarHeight, // Height of the navigation bar
        items: _icons, // Use the dynamic icons list
        onTap: (index) {
          setState(() {
            currentScreen = index; // Update the current screen index
          });
          _pageController.jumpToPage(index); // Navigate to the selected page
          log('Current selected index: $index');
        },
      ),
    );
  }
}