import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:yes_sir/layout/root_view.dart';
import 'package:yes_sir/models/available_orders_model.dart';
import 'package:yes_sir/services/available_orders_service.dart';
import 'package:yes_sir/shared/shared/Network/firebase_notifications.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../shared/shared/assets.dart';
import '../Auth/login.dart';
import '../Auth/register.dart';
import 'available_one_order_details.dart';

class AvailableOrders extends StatefulWidget {
  const AvailableOrders({super.key});

  @override
  State<AvailableOrders> createState() => _AvailableOrdersState();
}

class _AvailableOrdersState extends State<AvailableOrders> {
  late Future<AvailableOrdersModel> futureOrders;
  final FirebaseNotifications _firebaseNotifications = FirebaseNotifications();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    futureOrders = fetchAvailableOrders(); // استدعاء خدمة جلب الطلبات
    log("token===>>$token");
  }

  void _loadOrders() {
    setState(() {
      futureOrders = fetchAvailableOrders();
    });
  }

  void _initializeNotifications() {
    _firebaseNotifications.initNotifications();

    // Set up the callback to refresh orders when a notification is received
    _firebaseNotifications.onOrderStatusChanged = (orderId) {
      if (mounted) {
        // Trigger the refresh indicator animation
        _refreshIndicatorKey.currentState?.show();
        // Then load new data
        _loadOrders();
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: worker==true ? kMainColorWorker : kMainColor,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back_ios),
        //   onPressed: () {
        //     navigateTo(context, const RootView());
        //   },
        // ),
        title: Text(
          AppLocalizations.of(context).translate("available_orders"),
          style: GoogleFonts.lato(
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: () async {
          _loadOrders();
          // Wait a bit to allow the refresh indicator to show
          await Future.delayed(const Duration(milliseconds: 500));
        },
        backgroundColor: kMainColor,
        color: Colors.white,
        child: FutureBuilder<AvailableOrdersModel>(
          future: futureOrders,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CupertinoActivityIndicator());

            } else if(token == null){
              return  Padding(
                padding:  const EdgeInsets.all(16.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      defaultButton(
                        height: screenHeight * 0.059,
                        width: screenWidth * 0.5,
                        function: () async {
                          navigateTo(context, const ShopLoginScreen());
                        },
                        text: AppLocalizations.of(context)
                            .translate("login"),
                        isUpperCase: true,
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      SizedBox(
                        width: screenWidth * 0.5,
                        height: screenHeight * 0.055,
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                              border:
                              Border.all(color: kMainColor),
                              borderRadius: BorderRadius.circular(
                                  CupertinoContextMenu
                                      .kOpenBorderRadius),
                            ),
                            child: TextButton(
                                onPressed: () {
                                  navigateTo(context, const ShopRegisterScreen());
                                },
                                child: FittedBox(
                                  fit: BoxFit.fill,
                                  child: Text(
                                    AppLocalizations.of(context).translate("create account"),
                                    style: GoogleFonts.poppins(
                                      textStyle: TextStyle(
                                          color: kMainColor,
                                          fontSize: screenWidth * 0.04,
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ))
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }else if (snapshot.hasError) {
              return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AppAssets.noSignal,
                        height: 100,
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Text(
                          style: const TextStyle(
                              color: Color(0xffF54D40),
                              fontSize: 18,
                              fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                          AppLocalizations.of(context)
                              .translate("orders load error")),
                    ],
                  ));

            } else if (snapshot.hasData) {
              final orders = snapshot.data!.data;
              if(orders!.isEmpty) {
                return Center(
                    child: Text(AppLocalizations.of(context).translate("orders empty")));
              }
              return ListView.builder(
                itemCount: orders.length ?? 0,
                itemBuilder: (context, index) {
                  return OrderItem(order: orders[index]); // عرض الطلب
                },
              );
            }
            return Center(
                child: Text(AppLocalizations.of(context).translate("orders empty")));
          },
        ),
      ),
    );
  }
}
class OrderItem extends StatelessWidget {
  final AvailableOrderData order;

  const OrderItem({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AvailableOrderDetailScreen(
              orderId: order.id!,
              status: order.status ?? "",
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white.withOpacity(.9),
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${AppLocalizations.of(context).translate("order_id")}: ${order.id}",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.status! == "accepted_by_worker"
                          ? AppLocalizations.of(context).translate("accepted")
                          : order.status! == "pending"
                          ? AppLocalizations.of(context).translate("pending")
                          : order.status! == "start"
                          ? AppLocalizations.of(context).translate("start")
                          : order.status! == "end"
                          ? AppLocalizations.of(context).translate("end")
                          : order.status! == "finished"
                          ? AppLocalizations.of(context).translate("finished")
                          : order.status! == "finished_and_pay_online"
                          ? AppLocalizations.of(context).translate("finished_and_pay_online")
                          : order.status! == "finished_and_pay_cach"
                          ? AppLocalizations.of(context).translate("finished_and_pay_cach")
                          : order.status! == "cancelled"
                          ? AppLocalizations.of(context).translate("cancelled")
                          : AppLocalizations.of(context).translate("unknown"),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 8),
              Text(
                "${AppLocalizations.of(context).translate("order_createdAt")}: ${order.createdAt!}",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "${AppLocalizations.of(context).translate("visit_date")}: ${order.visitDate ?? ""}",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "${AppLocalizations.of(context).translate("visit_time")}: ${order.visitTime ?? ""}",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "${AppLocalizations.of(context).translate("visit_price")}: ${order.visitPrice!} $currency",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${AppLocalizations.of(context).translate("price")}: ${order.totalPrice} $currency",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 20, color: Colors.grey),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AvailableOrderDetailScreen(
                            orderId: order.id!,
                            status: order.status ?? "",
                          ),
                        ),
                      );
                    },
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case "pending":
        return Colors.orange;
      case "accepted_by_worker":
        return Colors.green;
      case "start":
        return Colors.greenAccent;
      case "end":
        return Colors.blue;
      case "cancelled":
        return Colors.red;
      case "finished":
        return Colors.purple;
      case "finished_and_pay_online":
        return Colors.teal;
      case "finished_and_pay_cach":
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String formatDate(String dateString) {
    // Parse the date string as UTC
    DateTime utcDateTime = DateTime.parse(dateString);

    // Convert UTC to local time
    DateTime localDateTime = utcDateTime.toLocal();

    // Format the local DateTime object into the desired format
    String formattedDate = DateFormat('dd MMM yyyy hh:mm a').format(localDateTime);

    return formattedDate;
  }
}
