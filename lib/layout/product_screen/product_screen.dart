import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/cart_cubit/cart_cubit.dart';
import 'package:yes_sir/cubits/get_one_product_cubit/get_one_product_cubit.dart';
import 'package:yes_sir/layout/Auth/login.dart';
import 'package:yes_sir/layout/reservation_details/reservation_details.dart';
import 'package:yes_sir/models/favorite_models.dart' as favorites;
import 'package:yes_sir/services/favorite_services.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../models/one_service_model.dart';
import '../../provider/cart_provider.dart';
import '../../shared/shared/app_colors.dart';
import '../../shared/shared/helper/quantity_provider.dart';
import '../../shared/shared/shared_constants.dart';
import '../../widgets/subtitle_text.dart';
import '../../widgets/title_text.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, this.serviceID});

  final String? serviceID;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int? productNotificationIdFromNotisScreen;
  int? productNotificationID;
  String? theProductID;
  bool isVacuumPackaging = false;
  int isPackaging = 0; // Default packaging value (0 for no, 1 for yes)

  Future<void> determineProductID() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (widget.serviceID != null) {
        theProductID = widget.serviceID;
      } else if (prefs.containsKey('product_id_from_notis_screen')) {
        theProductID = prefs.getInt('product_id_from_notis_screen')?.toString();
      } else if (prefs.containsKey('product_id')) {
        theProductID = prefs.getInt('product_id')?.toString();
      } else {
        theProductID = null;
      }
    });

    if (theProductID != null) {
      triggerProductCubit();
    } else {
      print('Error: Unable to determine product ID.');
    }
  }

  void triggerProductCubit() {
    final cubit = BlocProvider.of<GetOneProductCubit>(context, listen: false);
    cubit.getOneProduct(theProductID!, city_id.toString());
  }

  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    determineProductID();
    removeProductNotificationID();
    log("city_id==>>$city_id");
  }

  Future<void> updateFavoriteStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isFavorite = !isFavorite;
      prefs.setBool('favorite_$theProductID}', isFavorite);
    });
  }

  Future<void> removeProductNotificationID() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('product_id');
  }

  void addToCart(ServiceData service, int quantity) async {
    bool isSignInDone = await SharedPreferences.getInstance()
        .then((prefs) => prefs.getBool("IsSignInDone") ?? false);

    if (!isSignInDone) {
      navigateTo(context, const ShopLoginScreen());
      return;
    }

    // Debug: Check if cities and pivot are available
    if (service.cities == null || service.cities!.isEmpty) {
      print("Cities list is null or empty");
      return;
    }

    if (service.cities![0].pivot == null) {
      print("Pivot is null");
      return;
    }

    if (service.cities![0].pivot!.price == null) {
      print("Price is null");
      return;
    }

    // Calculate the total price
    double price = double.parse(service.cities![0].pivot!.price!.toString());
    double totalPrice = price * quantity;

    print("Price: $price, Quantity: $quantity, Total Price: $totalPrice");

    final cartProduct = ServiceModel(
      status: true,
      data: service..quantity = quantity, // Pass the correct quantity
    );

    // Add the service to the cart using CartProvider
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    cartProvider.addServiceToCart(service: cartProduct);

    Constants.showToast(
      msg: '${AppLocalizations.of(context).translate("added to cart")} ${service.titleAr}',
      gravity: ToastGravity.BOTTOM,
      color: AppColors.green,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final quantityProvider = Provider.of<QuantityProvider>(context);
    int quantity = quantityProvider.getQuantity(theProductID ?? "1");

    return BlocBuilder<GetOneProductCubit, GetOneProductState>(
      builder: (context, state) {
        if (state is GetOneProductLoading) {
          return const Center(
            child: CupertinoActivityIndicator(),
          );
        } else if (state is GetOneProductSuccess) {
          final product = state.product.data;
          favorites.AddToFavoriteModel favoriteProduct =
          favorites.AddToFavoriteModel(product_id: product!.id.toString());

          return Scaffold(
            appBar: AppBar(
              title: Text(
                product.titleAr!,
                style: TextStyle(
                    fontSize: size.width * 0.05,
                    fontWeight: FontWeight.w500),
              ),
              backgroundColor: kMainColor,
              leading: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                  )),
              // actions: [
              //   IconButton(
              //     onPressed: () async {
              //       bool? isSignInDone = false;
              //
              //       await SharedPreferences.getInstance().then((prefs) {
              //         setState(() {
              //           isSignInDone = prefs.getBool("IsSignInDone") ?? false;
              //         });
              //       });
              //
              //       if (isSignInDone == true) {
              //         if (isFavorite) {
              //           deleteFromFavoriteService(product.id!);
              //         } else {
              //           addToFavoriteService(favoriteProduct);
              //         }
              //
              //         updateFavoriteStatus();
              //       } else {
              //         navigateTo(context, const ShopLoginScreen());
              //       }
              //     },
              //     icon: Icon(
              //       isFavorite ? Icons.favorite : Icons.favorite_border,
              //       size: size.width * 0.085,
              //     ),
              //   ),
              //   SvgPicture.asset(
              //     "assets/images/home_icons/vertical_dots.svg",
              //     height: size.height * 0.035,
              //     color: Colors.white,
              //   )
              // ],
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04,vertical: size.height * 0.02),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: product.photo ?? "",
                          errorWidget: (context, url, error) {
                            return const Icon(Icons.error);
                          },
                        )),
                    Center(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(size.width * 0.055),
                        decoration: const BoxDecoration(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(22),
                                topRight: Radius.circular(22))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.titleAr!,
                              style: TextStyle(
                                  fontSize: size.width * 0.05,
                                  fontWeight: FontWeight.w500),
                            ),
                            SizedBox(height: size.height * 0.007),
                            Text(
                              product.titleEn!,
                              style: TextStyle(fontSize: size.width * 0.035),
                            ),

                            SizedBox(height: size.height * 0.02),
                            Text(
                              AppLocalizations.of(context).translate("price"),
                              style: TextStyle(fontSize: size.width * 0.04),
                            ),
                            SizedBox(height: size.height * 0.012),
                            Text(
                              '${product.cities![0].pivot!.price} ${AppLocalizations.of(context).translate("currency")}',
                              style: TextStyle(
                                  fontSize: size.width * 0.045,
                                  fontWeight: FontWeight.bold),
                            ),

                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            //   children: [
                            //     const TitlesTextWidget(label: "About this service"),
                            //     SubtitleTextWidget(
                            //         label: "In ${product.description_ar}"),
                            //   ],
                            // ),
                            SubtitleTextWidget(
                                label: "${product.description_ar}"),

                            const SizedBox(),
                            // Row(
                            //   children: [
                            //     Text(
                            //       AppLocalizations.of(context)
                            //           .translate("quantity"),
                            //       style: TextStyle(fontSize: size.width * 0.04),
                            //     ),
                            //     SizedBox(width: size.width * 0.02),
                            //     IconButton(
                            //       onPressed: () {
                            //         quantityProvider.decreaseQuantity(theProductID!);
                            //       },
                            //       icon: Icon(
                            //         Icons.remove,
                            //         size: size.width * 0.07,
                            //       ),
                            //     ),
                            //     Text(
                            //       quantity.toString(),
                            //       style: TextStyle(fontSize: size.width * 0.05),
                            //     ),
                            //     IconButton(
                            //       onPressed: () {
                            //         quantityProvider.increaseQuantity(theProductID!);
                            //       },
                            //       icon: Icon(
                            //         Icons.add,
                            //         size: size.width * 0.07,
                            //       ),
                            //     ),
                            //   ],
                            // ),

                            // defaultButton(
                            //   function: () {
                            //     addToCart(product, quantity);
                            //     log("quantity==>>>$quantity");
                            //     log("price==>>>${product.cities![0].pivot!.price}");
                            //   },
                            //   text: AppLocalizations.of(context)
                            //       .translate("add to cart"),
                            // ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        } else if (state is GetOneProductFaluire) {
          return Center(child: Text(state.errMessage));
        } else {
          return const Center(
            child: Text('Unexpected state'),
          );
        }
      },
    );
  }
}