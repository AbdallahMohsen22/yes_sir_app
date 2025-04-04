import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/finish_order_cuibt/finish_order_cuibt.dart';
import 'package:yes_sir/cubits/finish_order_cuibt/finish_order_state.dart';
import 'package:yes_sir/cubits/pay_online_cubit/pay_online_cubit.dart';
import 'package:yes_sir/cubits/pay_online_cubit/pay_online_state.dart';
import 'package:yes_sir/layout/orders/track_order.dart';
import 'package:yes_sir/layout/rating/rate_worker.dart';
import 'package:yes_sir/layout/receipt/receipt_screen.dart';
import 'package:yes_sir/layout/root_view.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../cubits/accept_reject_product_client/accept_or_reject_product.dart';
import '../../cubits/accept_reject_product_client/accept_or_reject_product_state.dart';
import '../../cubits/cancel_order_cubit/cancel_order_cubit.dart';
import '../../cubits/cancel_order_cubit/cancel_order_state.dart';
import '../../cubits/orders_cubit/orders_cubit.dart';
import '../../services/orders_services.dart';
import '../../shared/shared/Network/firebase_notifications.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/shared_constants.dart';
import 'orders_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final int? orderId;
  final String? status;
  const OrderDetailScreen({super.key, this.orderId, this.status});

  @override
  _OrderDetailScreenState createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool? isOrderDeleted;
  String? orderTybe;
  int? theOrderID;
  final FirebaseNotifications _firebaseNotifications = FirebaseNotifications();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    determineOrderID();
    _initializeNotifications();
    isOrderDeleted = false;
    removeOrderNotificationID();
    super.initState();
  }
  void _loadOrders() {
    setState(() {
      BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);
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

  Future<void> determineOrderID() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (widget.orderId != null) {
        theOrderID = widget.orderId;
      } else if (prefs.containsKey('order_id_from_notis_screen')) {
        theOrderID = prefs.getInt('order_id_from_notis_screen');
      } else if (prefs.containsKey('order_id')) {
        theOrderID = prefs.getInt('order_id');
      } else {
        theOrderID = null;
      }
    });

    if (theOrderID != null) {
      triggerOrderCubit();
    } else {
      print('Error: Unable to determine order ID.');
    }
  }

  void triggerOrderCubit() {
    BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);
  }

  Future<void> removeOrderNotificationID() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('order_id');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    AppLocalizations.of(context).translate('order cancel timeout'),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
          BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);
        } else if (state is GetOneOrderSuccess) {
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
          final order = state.order.data?.order;
          final orderModel = state.order.data;
          return Scaffold(
            appBar: AppBar(
              backgroundColor: kMainColor,
              leading: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OrdersScreen(),
                    ),
                  ).then((_) {
                    // This callback is executed when returning to the previous screen
                    // You can trigger a refresh here if needed
                    const Center(child: CupertinoActivityIndicator());
                    setState(() {
                      fetchAllOrders(); // Refetch data
                    });
                  });
                },
                icon: const Icon(Icons.arrow_back_ios),
              ),
              title: Text(
                AppLocalizations.of(context).translate('order details'),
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
                _loadOrders;
                // Wait a bit to allow the refresh indicator to show
                await Future.delayed(const Duration(milliseconds: 500));
              },
              backgroundColor: kMainColor,
              color: Colors.white,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// Order Summary Section
                    _buildSection(
                      title: AppLocalizations.of(context).translate('order details'),
                      children: [
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('order id'),
                          value: order!.id.toString(),
                        ),
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('price'),
                          value: '${order.totalPrice} $currency',
                        ),
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('status'),
                          value: order.status! == "accepted_by_worker"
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
                          valueColor: _getStatusColor(order.status),
                        ),
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('order_createdAt'),
                          value: order.createdAt ?? '',
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// Note Section
                    _buildSection(
                      title: AppLocalizations.of(context).translate('note'),
                      children: [
                        Text(
                          order.note ?? 'No note available',
                          style: GoogleFonts.lato(
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    /// Services Section
                    _buildSection(
                      title: AppLocalizations.of(context).translate('services'),
                      children: [
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: order.services?.length ?? 0,
                          itemBuilder: (context, index) {
                            final service = order.services![index];
                            return ListTile(
                              leading: service.photo != null && service.photo!.isNotEmpty
                                  ? Image.network(
                                service.photo!,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                                  : const Icon(Icons.image_not_supported, size: 50),
                              title: Text(
                                service.titleAr ?? 'Unknown Service',
                                style: GoogleFonts.lato(
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              subtitle: Text(
                                '${AppLocalizations.of(context).translate('price')}: ${service.pivot!.price} $currency - ${AppLocalizations.of(context).translate('quantity')}: ${service.pivot?.quantity ?? 0}',
                                style: GoogleFonts.lato(
                                  textStyle: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// Products Section
                    order.products != null &&  order.products!.isNotEmpty?
                    _buildSection(
                      title: AppLocalizations.of(context).translate('products'),
                      children: [
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: order.products?.length ?? 0,
                          itemBuilder: (context, index) {
                            final product = order.products![index];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8.0),
                              child: ListTile(
                                title: Text(
                                  product.name ?? AppLocalizations.of(context).translate('unknown'),
                                  style: GoogleFonts.lato(
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                subtitle: Text(
                                  '${AppLocalizations.of(context).translate('price')}: ${product.price} $currency',
                                  style: GoogleFonts.lato(
                                    textStyle: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Accept Button
                                    if(product.clientApproved != 1)...{
                                      BlocConsumer<AcceptOrRejectProductCubit, AcceptOrRejectProductState>(
                                        listener: (context, state) {
                                          if (state is AcceptProductSuccess) {
                                            _showMessage(AppLocalizations.of(context).translate('product_accepted'));
                                            // Refetch order details to update the UI
                                            BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);
                                          } else
                                          if (state is AcceptProductFailure) {
                                            _showMessage(state.error);
                                          }
                                        },
                                        builder: (context, state) {
                                          return IconButton(
                                            icon: const Icon(Icons.check, color: Colors.green),
                                            onPressed: () async {
                                              await context.read<AcceptOrRejectProductCubit>().acceptProduct(product.id!);
                                            },
                                          );
                                        },
                                      ),

                                      const SizedBox(width: 8),

                                      // Reject Button
                                      BlocConsumer<AcceptOrRejectProductCubit, AcceptOrRejectProductState>(
                                        listener: (context, state) {
                                          if (state is RejectProductSuccess) {
                                            _showMessage(AppLocalizations.of(context).translate('product_rejected'));
                                            // Refetch order details to update the UI
                                            BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);
                                          } else
                                          if (state is RejectProductFailure) {
                                            _showMessage(state.error);
                                          }
                                        },
                                        builder: (context, state) {
                                          return IconButton(
                                            icon: const Icon(Icons.close, color: Colors.red),
                                            onPressed: () async {
                                              await context.read<AcceptOrRejectProductCubit>().rejectProduct(product.id!);
                                            },
                                          );
                                        },
                                      ),
                                    }else...{
                                       Text(AppLocalizations.of(context).translate('product_accepted'),
                                        style: const TextStyle(color: Colors.green),)
                                    }
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ) : Container(),

                    const SizedBox(height: 20),

                    /// Worker Information Section
                    order.status != "pending" ? _buildSection(
                      title: AppLocalizations.of(context).translate('worker_information'),
                      children: [
                        if (order.worker != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (order.worker!.photo != null && order.worker!.photo!.isNotEmpty)
                                Center(
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundImage: NetworkImage(order.worker!.photo!),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              // Display the client's rating as stars
                              if (order.worker!.rate != null)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    return Icon(
                                      index < order.worker!.rate! ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                    );
                                  }),
                                ),
                              const SizedBox(height: 10),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('full name'),
                                value: order.worker!.name ?? 'Unknown',
                              ),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('email'),
                                value: order.worker!.email ?? 'Unknown',
                              ),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('phone'),
                                value: order.worker!.phone ?? 'Unknown',
                              ),
                              const SizedBox(height: 10),

                              Center(
                                child: defaultButton(
                                  height: 50,
                                  width: 180.w,
                                  buttonColor: worker == true ? kMainColorWorker : kMainColor,
                                  function: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => RateWorkerDialog(workerId: order.worker!.id!, orderId: order.id!,),
                                    );

                                  },
                                  text: AppLocalizations.of(context).translate('rate_worker'),
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            AppLocalizations.of(context).translate('no_worker_information_available'),
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ) : Container(),

                    const SizedBox(height: 20),

                    /// Finish Order (pay cash)
                    order.status == "end"
                        ? BlocConsumer<FinishOrderCubit, FinishOrderState>(
                      listener: (context, state) {
                        if (state is FinishOrderSuccess) {
                          Constants.showToast(
                            msg: state.response['msg'],
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.green,
                          );

                          // Refetch order details to update the UI
                          BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);

                          // Navigate to ReceiptScreen after finishing the order
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReceiptScreen(orderModel: orderModel!), // Pass the order object
                            ),
                          );
                        } else if (state is FinishOrderFailure) {
                          Constants.showToast(
                            msg: state.error,
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.red,
                          );
                        }
                      },
                      builder: (context, state) {
                        return defaultButton(
                          buttonColor: worker == true ? kMainColorWorker : kMainColor,
                          function: () async {
                            await BlocProvider.of<FinishOrderCubit>(context).finishOrder(order.id!);
                          },
                          text: AppLocalizations.of(context).translate('finish_order'),
                        );
                      },
                    )
                        : Container(),

                    const SizedBox(height: 10),

                    /// Pay online
                    order.status == "end"
                        ? BlocConsumer<PayOnlineCubit, PayOnlineState>(
                      listener: (context, state) {
                        if (state is PayOnlineSuccess) {
                          // Refetch order details to update the UI
                          BlocProvider.of<OrdersCubit>(context).getOneOrdere(theOrderID!);

                          // Navigate to ReceiptScreen after successful payment
                          // Navigator.push(
                          //   context,
                          //   MaterialPageRoute(
                          //     builder: (context) => ReceiptScreen(order: order), // Pass the order object
                          //   ),
                          // );
                        } else if (state is PayOnlineFailure) {
                          Constants.showToast(
                            msg: state.error,
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.red,
                          );
                        }
                      },
                      builder: (context, state) {
                        return defaultButton(
                          buttonColor: worker == true ? kMainColorWorker : kMainColor,
                          function: () async {
                            await BlocProvider.of<PayOnlineCubit>(context).payOnline(order.id!, context);
                          },
                          text: AppLocalizations.of(context).translate('complete_payment'),
                        );
                      },
                    )
                        : Container(),

                    const SizedBox(height: 10),

                    ///track order
                    defaultButton(
                        buttonColor: worker == true ? kMainColorWorker : kMainColor,
                        function: () {
                          navigateTo(context, TrackOrderView(orderModel: orderModel!));
                        },
                        text: AppLocalizations.of(context).translate('track order')
                    ),
                    const SizedBox(height: 10),

                    /// cancel order
                    order.status != "canceled" &&  order.status == "pending"?
                    BlocConsumer<CancelOrderCubit,CancelOrderState>(
                      listener: (context, state) {
                        if (state is CancelOrderSuccess) {

                          Constants.showToast(
                            msg: state.response['msg'],
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.green,
                          );
                          navigateAndFinish(context, const RootView());
                          BlocProvider.of<OrdersCubit>(context).getAllOrderes();
                        } else if (state is CancelOrderFailure) {

                          Constants.showToast(
                            msg: state.error,
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.red,
                          );
                        }
                      },
                      builder: (context, state) {
                        return defaultButton(
                            buttonColor: worker == true ? kMainColorWorker : kMainColor,
                            function: () async{
                              await BlocProvider.of<CancelOrderCubit>(context).cancelOrder(order.id!);
                            },
                            text: AppLocalizations.of(context).translate('cancel_order')
                        );
                      },
                    ) : Container(),

                  ],
                ),
              ),
            ),
          );
        } else {
          return Center(
            child: Text(AppLocalizations.of(context).translate('empty order')),
          );
        }
      },
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.lato(
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow({required String label, required String value, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.lato(
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.lato(
              textStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black,
              ),
            ),
          ),
        ],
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
    DateTime utcDateTime = DateTime.parse(dateString);
    DateTime localDateTime = utcDateTime.toLocal();
    return DateFormat('dd MMM yyyy hh:mm a').format(localDateTime);
  }
}