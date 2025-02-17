import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/layout/orders/track_order.dart';

import '../../cubits/orders_cubit/orders_cubit.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
// تأكد من استيراد الخدمة الصحيحة

class OrderDetailScreen extends StatefulWidget {
  final int? orderId;
  final String? address; // إضافة خاصية لتمرير العنوان
  const OrderDetailScreen({super.key, this.orderId, this.address});

  @override
  _OrderDetailScreenState createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool? isOrderDeleted;
  String? orderTybe;
  int? theOrderID;
  Future<void> determineOrderID() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (widget.orderId != null) {
        // الأولوية للـ widget.productID
        theOrderID = widget.orderId;
      } else if (prefs.containsKey('order_id_from_notis_screen')) {
        // إذا كان هناك ID من شاشة الإشعارات
        theOrderID = prefs.getInt('order_id_from_notis_screen');
      } else if (prefs.containsKey('order_id')) {
        // إذا كان هناك ID من الإشعارات المحفوظة
        theOrderID = prefs.getInt('order_id');
      } else {
        theOrderID = null;
      }
    });

    if (theOrderID != null) {
      triggerOrderCubit();
    } else {
      print('Error: Unable to determine category Number.');
    }
  }

  void triggerOrderCubit() {
    BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);
  }

  Future<void> removeOrderNotificationID() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('order_id');
  }

  int? orderStatus;
  @override
  void initState() {
    determineOrderID();
    isOrderDeleted = false;
    removeOrderNotificationID();
    super.initState();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _getStatusText(int? status) {
    switch (status) {
      case 0:
        return AppLocalizations.of(context).translate('order canceled');
      case 1:
        return AppLocalizations.of(context).translate('placed');
      case 2:
        return AppLocalizations.of(context).translate('confirmed');
      case 3:
        return AppLocalizations.of(context).translate('shipped');
      case 4:
        return AppLocalizations.of(context).translate('out for delivery');
      case 5:
        return AppLocalizations.of(context).translate('delivered');
      default:
        return AppLocalizations.of(context).translate('unknown status');
    }
  }

  Color _getStatusColor(int? status) {
    switch (status) {
      case 0:
        return Colors.red; // ملغي
      case 1:
        return Colors.orange; // تم الإنشاء
      case 2:
        return Colors.blue; // مؤكد
      case 3:
        return Colors.purple; // مشحون
      case 4:
        return Colors.teal; // جاري التوصيل
      case 5:
        return Colors.green; // تم التوصيل
      default:
        return Colors.grey; // حالة غير معروفة
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    return BlocConsumer<OrdersCubit, OrdersState>(
      listener: (context, state) {
        if (state is DeleteOrderSuccess) {
          _showMessage(state.deleteOrderSuccessMessage);
          Navigator.pop(context);

          BlocProvider.of<OrdersCubit>(context).getAllOrderes();
        } else if (state is DeleteOrderFaluire) {
          _showMessage(state.deleteOrderFaluireMessage);
          showDialog(
            context: context,
            builder: (context) {
              return Center(
                child: AlertDialog(
                  alignment: Alignment.center,
                  content: Text(
                    textAlign: TextAlign.center,
                    AppLocalizations.of(context)
                        .translate('order cancel timeout'),
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
          BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);
        } else if (state is GetOneOrderSuccess) {
          // Reset isOrderDeleted when a new order is fetched
          setState(() {
            isOrderDeleted = false;
          });
        }
      },
      builder: (context, state) {
        if (state is GetOneOrderLoading) {
          return const Center(
            child: CupertinoActivityIndicator(),
          );
        } else if (state is GetOneOrderSuccess) {
          final order = state.order.data;
          orderStatus = order?.status;
          orderTybe = order?.type.toString();
          if (orderTybe == "0") {
            isOrderDeleted = true;
          } else if (orderTybe == " 1") {
            isOrderDeleted = false;
          }

          return Scaffold(
            floatingActionButton: const MovableFloatingButton(),
            appBar: AppBar(
              leading: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back_ios)),
              title: Text(
                AppLocalizations.of(context).translate('order details'),
                style: GoogleFonts.lato(
                  textStyle: const TextStyle(
                    // color: Color(0xFF293041),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ' ${AppLocalizations.of(context).translate("order id")}: ${order!.id}',
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                // color: Color(0xFF293041),
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${AppLocalizations.of(context).translate("price")}: ${order.price}',
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                // color: Color(0xFF293041),

                                //letterSpacing: .5,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${AppLocalizations.of(context).translate("history")}: ${order.createdAt}',
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                // color: Color(0xFF293041),

                                //letterSpacing: .5,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          isOrderDeleted!
                              ? Text(
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  AppLocalizations.of(context)
                                      .translate('order canceled'),
                                )
                              : Text(
                                  _getStatusText(orderStatus),
                                  style: GoogleFonts.lato(
                                    textStyle: TextStyle(
                                      color: _getStatusColor(orderStatus),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                          isOrderDeleted!
                              ? const SizedBox()
                              : defaultButton(
                                  height: height * 0.06,
                                  function: () {
                                    navigateTo(
                                        context,
                                        TrackOrderView(
                                            orderStatus: orderStatus!));
                                  },
                                  text: AppLocalizations.of(context)
                                      .translate("track order"))
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              AppLocalizations.of(context).translate("address"),
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          Text(
                            widget.address ?? 'غير متوفر',
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                // color: Color(0xFF293041),
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context).translate("products"),
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                // color: Color(0xFF293041),
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: order.products?.length ?? 0,
                            itemBuilder: (context, index) {
                              final product = order.products![index];
                              return ListTile(
                                leading: product.photo != null &&
                                        product.photo!.isNotEmpty
                                    ? Image.network(
                                        product.photo!,
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return const Icon(
                                              Icons.image_not_supported,
                                              size:
                                                  50); // صورة افتراضية عند الخطأ
                                        },
                                      )
                                    : const Icon(Icons.image_not_supported,
                                        size:
                                            50), // صورة افتراضية عند عدم وجود الصورة
                                title: Text(
                                  product.title ?? 'منتج غير معروف',
                                  style: GoogleFonts.lato(
                                    textStyle: const TextStyle(
                                      // color: Color(0xFF293041),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                subtitle: Text(
                                  '${AppLocalizations.of(context).translate("price")}: ${product.price} LE - ${AppLocalizations.of(context).translate("quantity")}: ${product.pivot?.amount ?? 0}',
                                  style: GoogleFonts.lato(
                                    textStyle: const TextStyle(
                                      // color: Color(0xFF293041),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  isOrderDeleted!
                      ? const SizedBox()
                      : Column(
                          children: [
                            Center(
                                child: Text(
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                    AppLocalizations.of(context)
                                        .translate('order cancel notify'))),
                            defaultButton(
                              function: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text(AppLocalizations.of(context).translate('cancel order')),
                                      content: Text(AppLocalizations.of(context).translate('confirm_cancel_order')),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop(); // Close the dialog without doing anything
                                          },
                                          child: Text(AppLocalizations.of(context).translate('no')),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            BlocProvider.of<OrdersCubit>(context).deleteOrder(theOrderID!);
                                            isOrderDeleted = true;
                                            Navigator.of(context).pop(); // Close the dialog after confirmation
                                          },
                                          child: Text(AppLocalizations.of(context).translate('yes')),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              text: AppLocalizations.of(context).translate('cancel order'),
                            )
                          ],
                        ),
                ],
              ),
            ),
          );
        } else {
          return Center(
            child: Text(AppLocalizations.of(context).translate("empty order")),
          );
        }
      },
    );
  }
}
