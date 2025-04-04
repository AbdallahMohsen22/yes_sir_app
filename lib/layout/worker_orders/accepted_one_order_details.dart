import 'dart:developer';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/approve_order_worker/approve_order_worker_state.dart';
import 'package:yes_sir/cubits/request_product_worker/request_product_state.dart';
import 'package:yes_sir/layout/orders/track_order.dart';
import 'package:yes_sir/layout/rating/rate_client.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../cubits/approve_order_worker/approve_order_worker_cubit.dart';
import '../../cubits/orders_cubit/orders_cubit.dart';
import '../../cubits/request_product_worker/request_product_cubit.dart';
import '../../services/orders_services.dart';
import '../../shared/shared/Network/firebase_notifications.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/shared_constants.dart';
import 'accepted_all_orders.dart';

class AcceptedOneOrderDetails extends StatefulWidget {
  final int? orderId;
  final String? status;
  const AcceptedOneOrderDetails({super.key, this.orderId, this.status});

  @override
  _AcceptedOneOrderDetailsState createState() => _AcceptedOneOrderDetailsState();
}

class _AcceptedOneOrderDetailsState extends State<AcceptedOneOrderDetails> {
  final FirebaseNotifications _firebaseNotifications = FirebaseNotifications();
  bool? isOrderDeleted;
  String? orderTybe;
  int? theOrderID;
  final TextEditingController _requestDescriptionController = TextEditingController();
  final TextEditingController _requestPriceController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  @override
  void dispose() {
    _requestDescriptionController.dispose();
    _requestPriceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    determineOrderID();
    isOrderDeleted = false;
    removeOrderNotificationID();
    _initializeNotifications();
    //BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(widget.orderId!);
    super.initState();
  }
  void _initializeNotifications() {
    _firebaseNotifications.initNotifications();

    // Set up the callback to refresh orders when a notification is received
    _firebaseNotifications.onOrderStatusChanged = (orderId) {
      if (mounted) {
        setState(() {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AcceptedOneOrderDetails(),
            ),
          ).then((_) {
            // This callback is executed when returning to the previous screen
            // You can trigger a refresh here if needed
            const Center(child: CupertinoActivityIndicator());
            setState(() {
              BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(theOrderID!); // Refetch data
            });
          });
        });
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
    BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(theOrderID!);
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
         if (state is GetOneOrderSuccess) {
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
              backgroundColor: worker==true ? kMainColorWorker : kMainColor,
              leading: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AcceptedAllOrders(),
                    ),
                  ).then((_) {
                    // This callback is executed when returning to the previous screen
                    // You can trigger a refresh here if needed
                    const Center(child: CupertinoActivityIndicator());
                    setState(() {
                      fetchAcceptedOrdersWorker(); // Refetch data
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
              onRefresh: () { return BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(theOrderID!); },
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
                      ],
                    ),
                    const SizedBox(height: 20),

                    /// Note Section
                    _buildSection(
                      title: AppLocalizations.of(context).translate('note'),
                      children: [
                        Text(
                          order.note ?? AppLocalizations.of(context).translate('no_note_available'),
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

                    const SizedBox(height: 10),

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
                              const SizedBox(height: 10),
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
                                value: order.client!.name ?? AppLocalizations.of(context).translate('unknown'),
                              ),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('email'),
                                value: order.client!.email ?? AppLocalizations.of(context).translate('unknown'),
                              ),
                              _buildDetailRow(
                                label: AppLocalizations.of(context).translate('phone'),
                                value: order.client!.phone ?? AppLocalizations.of(context).translate('unknown'),
                              ),
                              const SizedBox(height: 10),

                              /// Rate Client Button
                              Center(
                                child: defaultButton(
                                  height: 50,
                                  width: 150,
                                  buttonColor: worker == true ? kMainColorWorker : kMainColor,
                                  function: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => RateClientDialog(clientId: order.client!.id!, orderId: order.id!,),
                                    );
                                  },
                                  text: AppLocalizations.of(context).translate('rate_client'),
                                ),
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

                    const SizedBox(height: 20),

                    /// Add the Request Tools Section
                    order.status == "accepted_by_worker" && order.canAddProduct == 1 ?
                    BlocConsumer<RequestProductCubit,RequestProductState>(
                      listener: (context, state) {
                        if (state is RequestProductSuccess) {

                          Constants.showToast(
                            msg: state.response['msg'],
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.green,
                          );
                          BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(theOrderID!);

                        } else if (state is RequestProductFailure) {

                          Constants.showToast(
                            msg: state.error,
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.red,
                          );
                        }
                      },
                      builder: (context, state) {
                        return _buildSection(
                          title: AppLocalizations.of(context).translate('request_tools'),
                          children: [
                            TextFormField(
                              controller: _requestDescriptionController,
                              keyboardType: TextInputType.text,
                              maxLines: 4,
                              decoration: InputDecoration(
                                  alignLabelWithHint: true,
                                  labelText: AppLocalizations.of(context).translate('description'),
                                  border: const OutlineInputBorder(),
                                  hintText: " مثال: مسامير10 سم",
                                  hintStyle: const TextStyle(color: Colors.grey),
                                  hintMaxLines: 4,
                              ),
                            ),
                            // const SizedBox(height: 10),
                            // TextFormField(
                            //   controller: _quantityController,
                            //   keyboardType: TextInputType.number,
                            //   decoration: InputDecoration(
                            //     labelText: AppLocalizations.of(context).translate('quantity'),
                            //     border: const OutlineInputBorder(),
                            //   ),
                            // ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _requestPriceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context).translate('total_price'),
                                border: const OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Center(
                              child: defaultButton(
                                buttonColor: Colors.blue,
                                function: () async {
                                  if (_requestDescriptionController.text.isEmpty || _requestPriceController.text.isEmpty) {
                                    _showMessage(AppLocalizations.of(context).translate('fill_all_fields'));
                                    return;
                                  }

                                  final price = double.tryParse(_requestPriceController.text);
                                  if (price == null) {
                                    _showMessage(AppLocalizations.of(context).translate('invalid_price'));
                                    return;
                                  }

                                  // final amount = int.tryParse(_quantityController.text);
                                  // if (amount == null) {
                                  //   _showMessage(AppLocalizations.of(context).translate('invalid_amount'));
                                  //   return;
                                  // }

                                  // Call the RequestProductCubit to send the request
                                  await context.read<RequestProductCubit>().requestProductWorker(
                                    orderId: order.id!,
                                    price: price,
                                    //amount: amount,
                                    name: _requestDescriptionController.text,
                                  );
                                  log("name= ${_requestDescriptionController.text} || price= $price");
                                  // Clear the fields after submission
                                  _requestDescriptionController.clear();
                                  _requestPriceController.clear();
                                },
                                text: AppLocalizations.of(context).translate('submit_request'),
                              ),
                            ),
                          ],
                        );
                      },
                    ) : Container(),

                    const SizedBox(height: 20),
                    /// track order
                    defaultButton(
                        buttonColor: worker == true ? kMainColorWorker : kMainColor,
                        function: () {
                          navigateTo(context, TrackOrderView(orderModel: orderModel!));
                        },
                        text: AppLocalizations.of(context).translate('track order')
                    ),

                    const SizedBox(height: 10),

                    /// Start Order Worker
                    order.status == "accepted_by_worker" ?
                    BlocConsumer<ApproveOrderWorkerCubit,ApproveOrderWorkerState>(
                      listener: (context, state) {
                        if (state is StartOrderWorkerSuccess) {

                          Constants.showToast(
                            msg: state.response['msg'],
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.green,
                          );

                          BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(theOrderID!);
                        } else if (state is StartOrderWorkerFailure) {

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
                              await BlocProvider.of<ApproveOrderWorkerCubit>(context).startOrderWorker(order.id!);
                            },
                            text: AppLocalizations.of(context).translate('start_order')
                        );
                      },
                    ) : Container(),

                    const SizedBox(height: 10),

                    /// End Order Worker
                    order.status == "start"
                        ? BlocConsumer<ApproveOrderWorkerCubit, ApproveOrderWorkerState>(
                      listener: (context, state) {
                        if (state is EndOrderWorkerSuccess) {
                          Constants.showToast(
                            msg: state.response['msg'],
                            gravity: ToastGravity.BOTTOM,
                            color: Colors.green,
                          );
                          BlocProvider.of<OrdersCubit>(context).getOneAcceptedOrder(theOrderID!);
                        } else if (state is EndOrderWorkerFailure) {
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
                            await _showEndOrderDialog(context, order.id!,order.totalPrice!);
                          },
                          text: AppLocalizations.of(context).translate('end_order'),
                        );
                      },
                    )
                        : Container(),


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
  Future<void> _showEndOrderDialog(BuildContext context, int orderId, String orderPrice) async {
    final TextEditingController priceController = TextEditingController();
    final TextEditingController noteController = TextEditingController();
    File? selectedPhoto;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).translate('end_order')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              defaultFormField(
                controller: priceController..text = orderPrice,
                label: AppLocalizations.of(context).translate('total_price'),
                type: TextInputType.number,
              ),
              const SizedBox(height: 16),
              defaultFormField(
                controller: noteController,
                label: AppLocalizations.of(context).translate('note'),
                type: TextInputType.text,
                maxLines: 3, // Allow multiple lines for the note
              ),
              // const SizedBox(height: 16),
              // ElevatedButton(
              //   onPressed: () async {
              //     final ImagePicker picker = ImagePicker();
              //     final XFile? image = await picker.pickImage(source: ImageSource.gallery);
              //     if (image != null) {
              //       selectedPhoto = File(image.path);
              //       // Refresh the dialog to show the selected photo
              //       Navigator.of(context).pop();
              //       _showEndOrderDialog(context, orderId, orderPrice); // Reopen the dialog
              //     }
              //   },
              //   child: Text(AppLocalizations.of(context).translate('upload_photo')),
              // ),
              // if (selectedPhoto != null)
              //   Column(
              //     children: [
              //       Image.file(
              //         selectedPhoto!,
              //         height: 100,
              //         width: 100,
              //         fit: BoxFit.cover,
              //       ),
              //       TextButton(
              //         onPressed: () {
              //           selectedPhoto = null; // Remove the photo
              //           Navigator.of(context).pop(); // Close the dialog
              //           _showEndOrderDialog(context, orderId, orderPrice); // Reopen the dialog
              //         },
              //         child: Text(AppLocalizations.of(context).translate('remove_photo')),
              //       ),
              //     ],
              //   ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text(AppLocalizations.of(context).translate('cancel')),
            ),
            TextButton(
              onPressed: () async {
                final String price = priceController.text.trim();
                final String note = noteController.text.trim();

                if (price.isEmpty) {
                  Constants.showToast(
                    msg: AppLocalizations.of(context).translate('enter_price'),
                    gravity: ToastGravity.BOTTOM,
                    color: Colors.red,
                  );
                  return;
                }

                // Close the dialog
                Navigator.of(context).pop();

                // Call the endOrderWorker method
                await BlocProvider.of<ApproveOrderWorkerCubit>(context).endOrderWorker(
                  orderId,
                  selectedPhoto,
                  price,
                  note,
                );
              },
              child: Text(AppLocalizations.of(context).translate('submit')),
            ),
          ],
        );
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