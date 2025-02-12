import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/layout/cart/success_view.dart';
import 'dart:convert';
import '../../cubits/cart_cubit/cart_cubit.dart';
import '../../models/one_product_model.dart';
import '../../services/address_services.dart';
import '../../shared/shared/Network/end_points.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/constants.dart';
import '../Auth/login.dart';
import '../Auth/register.dart';
import '../orders/orders_screen.dart';
import '../orders/payment_form_screen.dart';
import '../orders/shipping_address_screen.dart';
import '../orders/webview_screen.dart';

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

    final cartState = context.read<CartCubit>().state;
    if (cartState is! CartSuccess || cartState.products.isEmpty) {
      return;
    }

    String? token = await SharedPreferences.getInstance()
        .then((value) => value.getString("token"));

    var requestData = {
      'address_id': addressId,
      'payment_type': paymentType,
    };

    final products = (cartState).products;
    for (int i = 0; i < products.length; i++) {
      requestData['products[$i][id]'] = products[i].data!.id.toString();
      requestData['products[$i][amount]'] = products[i].data!.quantity.toString();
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
          context.read<CartCubit>().clearCart();

          if (paymentType == 'online') {
            String paymentLink = responseData['data']['link'];
            if (context.mounted) {
              _openPaymentLink(paymentLink);
            }
          }
        }
      }
    } catch (e,stackTrace) {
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
                  //if (addresses.data!.isEmpty)
                    Center(
                        child: defaultButton(
                            function: () {
                              Navigator.pop(context);
                              navigateTo(
                                  context, const ShippingAddressScreen());
                            },
                            text: AppLocalizations.of(context)
                                .translate('add new address'))),
                  //else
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kMainColor,
        centerTitle: false,
        title: Text(
          AppLocalizations.of(context).translate('cart'),
          style: GoogleFonts.poppins(
            textStyle: TextStyle(
              fontSize: MediaQuery.of(context).size.width * 0.06,
            ),
          ),
        ),
        // actions: [
        //   TextButton(
        //       onPressed: () {
        //         navigateTo(context, const OrdersScreen());
        //       },
        //       child: Text(
        //         AppLocalizations.of(context).translate('previos orders'),
        //         style: TextStyle(
        //             fontSize: MediaQuery.of(context).size.width * 0.045,
        //             fontWeight: FontWeight.bold,
        //             color: kMainColor),
        //       ))
        // ],
      ),
      body: token != null ?
      BlocConsumer<CartCubit, CartState>(
        listener: (context, state) {

          setState(() {});
        },
        builder: (context, state) {
          if (state is CartSuccess) {
            if (state.products.isEmpty) {
              return Center(
                child:
                Text(AppLocalizations.of(context).translate('Empty Cart')),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                return Padding(
                  padding: EdgeInsets.all(constraints.maxWidth * 0.05),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: state.products.length,
                          itemBuilder: (context, index) {
                            final item = state.products[index];
                            return CartItemTile(
                              data: item.data!,
                              onRemove: () {
                                context.read<CartCubit>().removeProduct(item);
                              },
                              onQuantityChange: (change) {
                                context
                                    .read<CartCubit>()
                                    .updateQuantity(item, change);
                              },
                              constraints: constraints,
                            );
                          },
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).translate('Subtotal'),
                            style: GoogleFonts.lato(
                              textStyle: TextStyle(
                                fontSize: constraints.maxWidth * 0.045,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${0} LE',
                            style: TextStyle(
                                fontSize: constraints.maxWidth * 0.045,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).translate('Shipping fees'),
                            style: GoogleFonts.lato(
                              textStyle: TextStyle(
                                fontSize: constraints.maxWidth * 0.045,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${0} LE',
                            style: TextStyle(
                                fontSize: constraints.maxWidth * 0.045,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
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
                            '${context.read<CartCubit>().totalPrice} LE',
                            style: TextStyle(
                                fontSize: constraints.maxWidth * 0.045,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      SizedBox(height: constraints.maxHeight * 0.02),
                      Padding(
                        padding:  EdgeInsets.only(bottom: 95.h),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 7,
                              child: defaultButton(
                                function: () {
                                  _showAddressSelectionBottomSheet(context, true);
                                },
                                text: AppLocalizations.of(context)
                                    .translate('CheckOut'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ) :
      Padding(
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
      ),
    );
  }
}

class CartItemTile extends StatelessWidget {
  final Data data;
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
    double itemPrice = (double.tryParse(data.price ?? '0') ?? 0.0) * quantity;

    return Card(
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
                    data.title ?? 'Unknown Product',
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
                  onPressed: () => onQuantityChange(-1),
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
              icon: Icon(Icons.delete,
                  color: Colors.red, size: constraints.maxWidth * 0.06),
            ),
          ],
        ),
      ),
    );
  }
}