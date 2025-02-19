import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../cubits/make_order/make_order_cuibt.dart';
import '../../cubits/make_order/make_order_state.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/helper/quantity_provider.dart';

class ReservationDetails extends StatefulWidget {
  final String? serviceID;
  const ReservationDetails({super.key, this.serviceID});

  @override
  _ReservationDetailsState createState() => _ReservationDetailsState();
}

class _ReservationDetailsState extends State<ReservationDetails> {
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  File? _image;
  //int _quantity = 1;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  Future<void> _pickTime() async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        _timeController.text = pickedTime.format(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final quantityProvider = Provider.of<QuantityProvider>(context);
    int _quantity = quantityProvider.getQuantity(widget.serviceID ?? "1");
    return Scaffold(
      appBar: AppBar(
          title: Text(AppLocalizations.of(context).translate("make_order")),
        backgroundColor: kMainColor,
      ),
      body: BlocConsumer<OrderCubit, OrderState>(
        listener: (context, state) {
          if (state is OrderSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order Created Successfully!')),
            );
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
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quantity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove),
                        onPressed: () {
                          if (_quantity > 1) {
                            quantityProvider
                                .decreaseQuantity(
                                widget.serviceID!);
                          }
                        },
                      ),
                      Text('$_quantity', style: TextStyle(fontSize: 18)),
                      IconButton(
                        icon: Icon(Icons.add),
                        onPressed: () {
                          quantityProvider
                              .increaseQuantity(
                              widget.serviceID!);
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text('Additional Notes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextField(
                    controller: _noteController,
                    decoration: InputDecoration(border: OutlineInputBorder(), hintText: 'Enter details'),
                    maxLines: 3,
                  ),
                  SizedBox(height: 16),
                  Text('Upload Image', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  _image != null
                      ? Image.file(_image!, height: 100)
                      : Text('No image selected'),
                  ElevatedButton(onPressed: _pickImage, child: Text('Choose Image')),
                  SizedBox(height: 16),
                  Text('Select Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextField(
                    controller: _dateController,
                    decoration: InputDecoration(border: OutlineInputBorder(), hintText: 'Select Date'),
                    readOnly: true,
                    onTap: _pickDate,
                  ),
                  SizedBox(height: 16),
                  Text('Select Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  TextField(
                    controller: _timeController,
                    decoration: InputDecoration(border: OutlineInputBorder(), hintText: 'Select Time'),
                    readOnly: true,
                    onTap: _pickTime,
                  ),
                  SizedBox(height: 16),
                  defaultButton(
                    function: () {
                      context.read<OrderCubit>().makeOrder(
                        tradeId: 1,
                        note: _noteController.text,
                        photo: _image?.path,
                        services: [
                          {"service_id": 1, "quantity": _quantity},
                        ],
                      );
                      //addToCart(product, quantity,isPackaging: isPackaging.toString());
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
  // void addToCart(Data product, int quantity, {String isPackaging = "0"}) async {
  //   bool isSignInDone = await SharedPreferences.getInstance()
  //       .then((prefs) => prefs.getBool("IsSignInDone") ?? false);
  //
  //   if (!isSignInDone) {
  //     navigateTo(context, const ShopLoginScreen());
  //     return;
  //   }
  //
  //   // Calculate the total price including packaging if applicable
  //   double totalPrice = double.parse(product.price!);
  //   if (isPackaging == "1") {
  //     totalPrice += double.parse(product.packaging!);
  //   }
  //
  //   final cartProduct = ProductModel(
  //     status: true,
  //     data: product..quantity = quantity..price = totalPrice.toString(),
  //   );
  //
  //   context.read<CartCubit>().addProduct(cartProduct);
  //
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text(
  //         '${product.title} ${AppLocalizations.of(context).translate("added to cart")}',
  //       ),
  //     ),
  //   );
  // }
}
