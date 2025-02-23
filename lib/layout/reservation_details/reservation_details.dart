import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:yes_sir/layout/root_view.dart';
import '../../cubits/make_order/make_order_cuibt.dart';
import '../../cubits/make_order/make_order_state.dart';
import '../../models/one_service_model.dart';
import '../../provider/cart_provider.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';

class ReservationDetails extends StatefulWidget {
  final List<ServiceModel> cartItems;

  const ReservationDetails({super.key, required this.cartItems});

  @override
  _ReservationDetailsState createState() => _ReservationDetailsState();
}

class _ReservationDetailsState extends State<ReservationDetails> {
  TextEditingController addressController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController timeController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        // Format the time as HH:mm
        timeController.text = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        title: Text(AppLocalizations.of(context).translate("make_order")),
      ),
      body: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is OrderSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order Created Successfully!')),
            );
            navigateAndFinish(context, const RootView());
            cartProvider.clearCart();
          } else if (state is OrderFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.error}')),
            );
          }
        },
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تفاصيل الطلب',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  // SizedBox(height: 16),
                  // Text(
                  //   'الخدمات',
                  //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  // ),
                  // SizedBox(height: 8),
                  // ...widget.cartItems.map((item) => ServiceItem(
                  //   serviceName: item.data!.titleAr ?? 'Unknown Service',
                  //   price: item.data!.cities?.first.pivot?.price ?? 0,
                  //   onQuantityChanged: (quantity) {
                  //     // Handle quantity change
                  //   },
                  // )).toList(),
                  const SizedBox(height: 16),
                  const Text(
                    'العنوان',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'أدخل العنوان',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تاريخ الزيارة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: dateController,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: 'اختر التاريخ',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () => _selectDate(context),
                      ),
                    ),
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'وقت الزيارة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: timeController,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: 'اختر الوقت',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.access_time),
                        onPressed: () => _selectTime(context),
                      ),
                    ),
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تفاصيل أكثر (اختياري)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'أضف تفاصيل إضافية',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  // Text(
                  //   'إضافة صور (اختياري)',
                  //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  // ),
                  // SizedBox(height: 8),
                  // Add image picker widget here
                  const SizedBox(height: 16),
                  defaultButton(
                    function: () {

                      context.read<OrderCubit>().makeOrder(
                        tradeId: widget.cartItems.first.data!.tradeId!,
                        note: noteController.text,
                        visitDate: dateController.text,
                        visitTime: timeController.text,
                        realAddress: addressController.text,
                        lat:"31.06665",
                        lng:"31.06665",
                        services: widget.cartItems.map((item) => {
                          "service_id": item.data!.id,
                          "quantity": item.data!.quantity,
                        }).toList(),
                      );
                      log("address==>>${addressController.text}");
                      log("tradeId==>>${widget.cartItems.first.data!.tradeId!}");
                      //log("services==>>${services}");
                    },
                    text: AppLocalizations.of(context).translate("make_order"),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ServiceItem extends StatelessWidget {
  final String serviceName;
  final int price;
  final Function(int) onQuantityChanged;

  const ServiceItem({
    required this.serviceName,
    required this.price,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(serviceName),
            Text('ر.س $price'),
            QuantitySelector(onQuantityChanged: onQuantityChanged),
          ],
        ),
      ),
    );
  }
}

class QuantitySelector extends StatelessWidget {
  final Function(int) onQuantityChanged;

  const QuantitySelector({required this.onQuantityChanged});

  @override
  Widget build(BuildContext context) {
    int quantity = 0;

    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: () {
            if (quantity > 0) {
              quantity--;
              onQuantityChanged(quantity);
            }
          },
        ),
        Text('$quantity'),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            quantity++;
            onQuantityChanged(quantity);
          },
        ),
      ],
    );
  }
}