import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../cubits/approve_order_worker/approve_order_worker_cubit.dart';
import '../../cubits/approve_order_worker/approve_order_worker_state.dart';
import '../../cubits/orders_cubit/orders_cubit.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/constants.dart';
import '../../shared/shared/shared_constants.dart';
import '../root_view.dart';

class AvailableOrderDetailScreen extends StatefulWidget {
  final int? orderId;
  final String? status;

  const AvailableOrderDetailScreen({super.key, this.orderId, this.status});

  @override
  _AvailableOrderDetailScreenState createState() => _AvailableOrderDetailScreenState();
}

class _AvailableOrderDetailScreenState extends State<AvailableOrderDetailScreen> {
  bool? isOrderDeleted;
  String? orderTybe;
  int? theOrderID;

  @override
  void initState() {

    determineOrderID();
    isOrderDeleted = false;
    removeOrderNotificationID();
    //BlocProvider.of<OrdersCubit>(context).getOneAvailableOrder(widget.orderId!);
    super.initState();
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
    BlocProvider.of<OrdersCubit>(context).getOneAvailableOrder(theOrderID!);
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
          //BlocProvider.of<OrdersCubit>(context).getAllOrderes();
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
          BlocProvider.of<OrdersCubit>(context).getOneAvailableOrder(theOrderID!);
        } else if (state is GetOneAvailableOrderSuccess) {
          setState(() {
            isOrderDeleted = false;
          });
        }
      },
      builder: (context, state) {
        if (state is GetOneAvailableOrderLoading) {
          return const Center(
            child: CupertinoActivityIndicator(),
          );
        } else if (state is GetOneAvailableOrderSuccess) {
          final order = state.order.data?.order;
          final orderModel = state.order.data;
          return Scaffold(
            appBar: AppBar(
              backgroundColor: worker==true ? kMainColorWorker : kMainColor,
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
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
              onRefresh: () { return BlocProvider.of<OrdersCubit>(context).getOneAvailableOrder(widget.orderId!); },
              backgroundColor: kMainColor,
              color: Colors.white,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Section
                    _buildSection(
                      title: AppLocalizations.of(context).translate('order details'),
                      children: [
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('order id'),
                          value: order!.id.toString(),
                        ),
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('visit_price'),
                          value: "${order.visitPrice!} $currency",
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
                          value: order.createdAt!,
                        ),
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('visit_date'),
                          value: order.visitDate ?? "",
                        ),
                        _buildDetailRow(
                          label: AppLocalizations.of(context).translate('visit_time'),
                          value: order.visitTime ?? "",
                        ),

                      ],
                    ),
                    const SizedBox(height: 20),

                    /// Note Section
                    _buildSection(
                      title: AppLocalizations.of(context).translate('note_client'),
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
                                '${AppLocalizations.of(context).translate('price')}: ${service.pivot!.price} LE - ${AppLocalizations.of(context).translate('quantity')}: ${service.pivot?.quantity ?? 0}',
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

                    /// Client Information Section
                    _buildSection(
                      title: AppLocalizations.of(context).translate('client_information'),
                      children: [
                        if (order.client != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (order.client!.photo != null && order.client!.photo!.isNotEmpty)
                                Center(
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundImage: NetworkImage(order.client!.photo!),
                                  ),
                                ),
                              // Display the client's rating as stars
                              if (order.client!.rate != null)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    return Icon(
                                      index < order.client!.rate! ? Icons.star : Icons.star_border,
                                      color: Colors.amber,
                                    );
                                  }),
                                ),
                              const SizedBox(height: 10),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('full name'),
                                value: order.client!.name ?? 'Unknown',
                              ),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('email'),
                                value: order.client!.email ?? 'Unknown',
                              ),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('phone'),
                                value: order.client!.phone ?? 'Unknown',
                              ),
                            ],
                          )
                        else
                          Text(
                            AppLocalizations.of(context).translate('no_client_information_available'),
                            style: GoogleFonts.lato(
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    /// Approve Order Worker
                    order.status == "pending" ?
                    BlocConsumer<ApproveOrderWorkerCubit,ApproveOrderWorkerState>(
                      listener: (context, state) {
                        if (state is ApproveOrderWorkerSuccess) {

                          Constants.showToast(
                            msg: state.response['msg'],
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.green,
                          );
                          navigateAndFinish(context, const RootView());
                          BlocProvider.of<OrdersCubit>(context).getAllOrderes();
                        } else if (state is ApproveOrderWorkerFailure) {

                          Constants.showToast(
                            msg: state.error,
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.red,
                          );
                        }
                      },
                      builder: (context, state) {
                        return defaultButton(
                            buttonColor: Colors.green,
                            function: () async{
                              await BlocProvider.of<ApproveOrderWorkerCubit>(context).approveOrderWorker(order.id!);
                            },
                            text: AppLocalizations.of(context).translate('approve_order')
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
}