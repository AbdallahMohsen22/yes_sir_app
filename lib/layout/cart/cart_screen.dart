import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/layout/cart/success_view.dart';
import 'package:yes_sir/models/one_service_model.dart';
import 'dart:convert';
import '../../cubits/cart_cubit/cart_cubit.dart';
import '../../provider/cart_provider.dart';
import '../../services/address_services.dart';
import '../../shared/shared/Network/end_points.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/constants.dart';
import '../Auth/login.dart';
import '../Auth/register.dart';
import '../orders/payment_form_screen.dart';
import '../orders/shipping_address_screen.dart';
import '../orders/webview_screen.dart';
import 'package:provider/provider.dart';

import '../reservation_details/reservation_details.dart';
import '../root_view.dart';


class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isDonateSelected = false;
  double vaccumPrice = 0.0;
  bool isVaccumSelected = false;

  Future<void> createOrder(
      String addressId,
      String paymentType,
      ) async {
    if (!context.mounted) return;

    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    if (cartProvider.getCartItems.isEmpty) {
      return;
    }

    String? token = await SharedPreferences.getInstance()
        .then((value) => value.getString("token"));

    var requestData = {
      'address_id': addressId,
      'payment_type': paymentType,
    };

    final services = cartProvider.getCartItems.values.toList();
    for (int i = 0; i < services.length; i++) {
      requestData['services[$i][id]'] = services[i].data!.id.toString();
      requestData['services[$i][amount]'] = services[i].data!.quantity.toString();
    }

    try {
      final response = await http.post(
        Uri.parse('$BASE_URL/order'),
        body: requestData,
        headers: {
          "Accept": "application/json",
          'Authorization': 'Bearer $token'
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == true) {
          cartProvider.clearCart();

          if (paymentType == 'online') {
            String paymentLink = responseData['data']['link'];
            if (context.mounted) {
              _openPaymentLink(paymentLink);
            }
          }
        }
      }
    } catch (e, stackTrace) {
      print('Error: ${e.toString()}');
      print('Error: ${stackTrace.toString()}');
    }
  }

  void _openPaymentLink(String link) {
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WebViewScreen(link: link),
      ),
    );
  }

  void _showPaymentTypeSelection(BuildContext context, String addressId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).translate('payment method')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Card(
                child: ListTile(
                  title: Text(AppLocalizations.of(context)
                      .translate('cash on delivery')),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    Navigator.pop(context);
                    navigateTo(context, const SuccessView());

                    await Future.delayed(const Duration(milliseconds: 100));
                    createOrder(
                      addressId,
                      'cash',
                    );
                  },
                ),
              ),
              Card(
                child: ListTile(
                  title: Text(
                      AppLocalizations.of(context).translate('online payment')),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    Navigator.pop(context);
                    navigateTo(context, const PaymentFormScreen());
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddressSelectionBottomSheet(
      BuildContext context, bool isDonate) async {
    final addresses = await fetchAllAddresses();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(context)
                        .translate('choose an address or payment method'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                      child: defaultButton(
                          function: () {
                            Navigator.pop(context);
                            navigateTo(
                                context, const ShippingAddressScreen());
                          },
                          text: AppLocalizations.of(context)
                              .translate('add new address'))),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                            child: isDonate == true
                                ? ListView.builder(
                              controller: scrollController,
                              itemCount: addresses.data!.length,
                              itemBuilder: (context, index) {
                                final address = addresses.data![index];
                                return Column(
                                  children: [
                                    Card(
                                      margin:
                                      const EdgeInsets.symmetric(
                                          vertical: 8.0),
                                      child: ListTile(
                                        title: Text(
                                          address.address!,
                                          style: const TextStyle(
                                              fontWeight:
                                              FontWeight.w600),
                                        ),
                                        trailing: const Icon(
                                            Icons.arrow_forward_ios),
                                        onTap: () {
                                          Navigator.pop(context);
                                          _showPaymentTypeSelection(
                                              context,
                                              address.id!.toString());
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 40),
                                    defaultButton(
                                      function: () {
                                        _showAddressSelectionBottomSheet(
                                            context, false);
                                      },
                                      text: AppLocalizations.of(context)
                                          .translate('Donate'),
                                    ),
                                  ],
                                );
                              },
                            )
                                : ListView.builder(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              controller: scrollController,
                              itemCount: 1,
                              itemBuilder: (context, index) {
                                final address = addresses.data![index];
                                return defaultButton(
                                    function: () {
                                      Navigator.pop(context);
                                      _showPaymentTypeSelection(context,
                                          address.id!.toString());
                                    },
                                    text: AppLocalizations.of(context)
                                        .translate('donate now'));
                              },
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        title: Text(
          AppLocalizations.of(context).translate('cart'),
          style: GoogleFonts.poppins(
            textStyle: TextStyle(
              fontSize: MediaQuery.of(context).size.width * 0.06,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            navigateTo(context, const RootView());
          },
        ),
      ),
      body: token != null
          ? cartProvider.getCartItems.isEmpty
          ? Center(
        child: Text(AppLocalizations.of(context).translate('empty_cart')),
      )
          : LayoutBuilder(
        builder: (context, constraints) {
          return Padding(
            padding: EdgeInsets.all(constraints.maxWidth * 0.05),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartProvider.getCartItems.length,
                    itemBuilder: (context, index) {
                      final service = cartProvider.getCartItems.values.toList()[index];
                      return CartItemTile(
                        data: service.data!,
                        onRemove: () {
                          cartProvider.removeService(serviceId: service.data!.id.toString());
                        },
                        onQuantityChange: (change) {
                          cartProvider.updateQuantity(
                            serviceId: service.data!.id.toString(),
                            quantity: (service.data!.quantity ?? 1) + change,
                          );
                        },
                        constraints: constraints,
                      );
                    },
                  ),
                ),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Text(
                //       AppLocalizations.of(context).translate('Subtotal'),
                //       style: GoogleFonts.lato(
                //         textStyle: TextStyle(
                //           fontSize: constraints.maxWidth * 0.045,
                //           fontWeight: FontWeight.w700,
                //         ),
                //       ),
                //     ),
                //     Text(
                //       '${0} LE',
                //       style: TextStyle(
                //           fontSize: constraints.maxWidth * 0.045,
                //           fontWeight: FontWeight.w600),
                //     ),
                //   ],
                // ),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Text(
                //       AppLocalizations.of(context).translate('Shipping fees'),
                //       style: GoogleFonts.lato(
                //         textStyle: TextStyle(
                //           fontSize: constraints.maxWidth * 0.045,
                //           fontWeight: FontWeight.w700,
                //         ),
                //       ),
                //     ),
                //     Text(
                //       '${0} LE',
                //       style: TextStyle(
                //           fontSize: constraints.maxWidth * 0.045,
                //           fontWeight: FontWeight.w600),
                //     ),
                //   ],
                // ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context).translate('Total'),
                      style: GoogleFonts.lato(
                        textStyle: TextStyle(
                          fontSize: constraints.maxWidth * 0.045,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${cartProvider.getTotal()} LE',
                      style: TextStyle(
                          fontSize: constraints.maxWidth * 0.045,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: constraints.maxHeight * 0.02),
                Padding(
                  padding: EdgeInsets.only(bottom: 95.h),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 7,
                        child: defaultButton(
                          function: () {
                            final cartProvider = Provider.of<CartProvider>(context, listen: false);
                            List<ServiceModel> cartItems = cartProvider.getCartItems.values.toList();
                            navigateTo(
                              context,
                              ReservationDetails(cartItems: cartItems),
                            );
                          },
                          text: AppLocalizations.of(context).translate('CheckOut'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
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
      ),
    );
  }
}

class CartItemTile extends StatelessWidget {
  final ServiceData data;
  final VoidCallback onRemove;
  final Function(int) onQuantityChange;
  final BoxConstraints constraints;

  const CartItemTile({
    super.key,
    required this.data,
    required this.onRemove,
    required this.onQuantityChange,
    required this.constraints,
  });

  @override
  Widget build(BuildContext context) {
    int quantity = data.quantity ?? 1;
    double itemPrice = 0.0;

    // Check if cities is not null and not empty
    if (data.cities != null && data.cities!.isNotEmpty) {
      // Check if pivot and price are not null
      if (data.cities![0].pivot?.price != null) {
        itemPrice = (double.tryParse(data.cities![0].pivot!.price.toString()) ?? 0.0) * quantity;
      }
    }

    return Card(
      color: Colors.white.withOpacity(.9),
      margin: EdgeInsets.symmetric(
          vertical: constraints.maxHeight * 0.01,
          horizontal: constraints.maxWidth * 0.02),
      child: Padding(
        padding: EdgeInsets.all(constraints.maxWidth * 0.02),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            data.photo != null && data.photo!.isNotEmpty
                ? Image.network(
              data.photo!,
              width: constraints.maxWidth * 0.2,
              height: constraints.maxWidth * 0.2,
              fit: BoxFit.cover,
            )
                : Icon(Icons.image, size: constraints.maxWidth * 0.15),
            SizedBox(width: constraints.maxWidth * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.titleAr ?? 'Unknown Service',
                    style: TextStyle(fontSize: constraints.maxWidth * 0.04),
                  ),
                  Text(
                    itemPrice.toStringAsFixed(2),
                    style: TextStyle(fontSize: constraints.maxWidth * 0.04),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => quantity > 1 ? onQuantityChange(-1) : onQuantityChange(0),
                  icon: Icon(Icons.remove_circle_outline,
                      size: constraints.maxWidth * 0.06),
                ),
                Text('$quantity',
                    style: TextStyle(fontSize: constraints.maxWidth * 0.04)),
                IconButton(
                  onPressed: () => onQuantityChange(1),
                  icon: Icon(Icons.add_circle_outline,
                      size: constraints.maxWidth * 0.06),
                ),
              ],
            ),
            IconButton(
              onPressed: onRemove,
              icon: Icon(Icons.delete_sharp,
                  color: Colors.red, size: constraints.maxWidth * 0.06),
            ),
          ],
        ),
      ),
    );
  }
}