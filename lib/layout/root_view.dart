import 'dart:developer';

import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yes_sir/layout/profile_and_settings/settings_and_profile_screen.dart';
import 'package:yes_sir/layout/worker_orders/accepted_all_orders.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../shared/shared/components/components.dart';
import 'worker_orders/available_orders.dart';
import 'cart/cart_screen.dart';
import 'favourite/favourite_screen.dart';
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
    // Initialize the screens list
    worker ==true ?
    screens = [
      const AcceptedAllOrders(),
      const NotificationsScreen(),
      const HomePage(),
      const AvailableOrders(),
      const SettingsAndProfileScreen(),
    ] :
    screens = [
      const CartScreen(),
      const NotificationsScreen(),
      const HomePage(),
      const OrdersScreen(),
      const SettingsAndProfileScreen(),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// List of screens to display in the PageView
  late List<Widget> screens;

  /// List of icons for the CurvedNavigationBar
  final List<Widget> _icons = [
    worker ==true ? Image.asset(
      'assets/images/accepted_orders.png',
      height: 30,
      width: 30,
      color: Colors.black,
    ) : SvgPicture.asset(
      'assets/images/ic_cart.svg',
      height: 30,
      width: 30,
      color: Colors.black,
    ),
    SvgPicture.asset(
      'assets/images/notification.svg',
      height: 30,
      width: 30,
      color: Colors.black,
    ),
    worker ==true ? Image.asset(
      'assets/images/home_worker.png',
      height: 30,
      width: 30,
      color: Colors.black,
    ) :SvgPicture.asset(
      "assets/images/home.svg",
      height: 30,
      width: 30,
      color: Colors.black,
    ),
    worker ==true ? Image.asset(
      'assets/images/available_orders.png',
      height: 30,
      width: 30,
      color: Colors.black,
    ) : Image.asset(
      'assets/images/reservation.png',
      height: 30,
      width: 30,
      color: Colors.black,
    ),
    Image.asset(
      'assets/images/setting.png',
      height: 30,
      width: 30,
      color: Colors.black,
    ),
  ];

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
        color:  worker==true ? kMainColorWorker : kMainColor, // Background color of the navigation bar
        buttonBackgroundColor: worker==true ? kMainColorWorker : kMainColor, // Color of the selected button
        backgroundColor: Colors.transparent, // Transparent background
        index: currentScreen, // Current selected index
        height: kBottomNavigationBarHeight, // Height of the navigation bar
        items: _icons.map((icon) {
          return icon;
        }).toList(),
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