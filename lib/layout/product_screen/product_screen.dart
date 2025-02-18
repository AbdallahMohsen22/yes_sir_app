import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/cart_cubit/cart_cubit.dart';
import 'package:yes_sir/cubits/get_one_product_cubit/get_one_product_cubit.dart';
import 'package:yes_sir/layout/Auth/login.dart';
import 'package:yes_sir/layout/reservation_details/reservation_details.dart';
import 'package:yes_sir/models/favorite_models.dart' as favorites;
import 'package:yes_sir/models/one_product_model.dart';
import 'package:yes_sir/services/favorite_services.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/components/components.dart';

import '../../shared/shared/helper/quantity_provider.dart';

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
    cubit.getOneProduct(theProductID!);
  }

  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    determineProductID();
    removeProductNotificationID();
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

  void addToCart(Data product, int quantity, {String isPackaging = "0"}) async {
    bool isSignInDone = await SharedPreferences.getInstance()
        .then((prefs) => prefs.getBool("IsSignInDone") ?? false);

    if (!isSignInDone) {
      navigateTo(context, const ShopLoginScreen());
      return;
    }

    // Calculate the total price including packaging if applicable
    double totalPrice = double.parse(product.price!);
    if (isPackaging == "1") {
      totalPrice += double.parse(product.packaging!);
    }

    final cartProduct = ProductModel(
      status: true,
      data: product..quantity = quantity..price = totalPrice.toString(),
    );

    context.read<CartCubit>().addProduct(cartProduct);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${product.title} ${AppLocalizations.of(context).translate("added to cart")}',
        ),
      ),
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

          return SafeArea(
            child: Scaffold(
              floatingActionButton: const MovableFloatingButton(),
              appBar: AppBar(
                leading: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      size: size.width * 0.1,
                    )),
                actions: [
                  IconButton(
                    onPressed: () async {
                      bool? isSignInDone = false;

                      await SharedPreferences.getInstance().then((prefs) {
                        setState(() {
                          isSignInDone = prefs.getBool("IsSignInDone") ?? false;
                        });
                      });

                      if (isSignInDone == true) {
                        if (isFavorite) {
                          deleteFromFavoriteService(product.id!);
                        } else {
                          addToFavoriteService(favoriteProduct);
                        }

                        updateFavoriteStatus();
                      } else {
                        navigateTo(context, const ShopLoginScreen());
                      }
                    },
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: size.width * 0.085,
                    ),
                  ),
                  SvgPicture.asset(
                    "assets/images/home_icons/vertical_dots.svg",
                    height: size.height * 0.035,
                    color: Colors.white,
                  )
                ],
              ),
              body: Padding(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
                child: Column(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: product.photo!,
                            errorWidget: (context, url, error) {
                              return const Icon(Icons.error);
                            },
                          )),
                    ),
                    Expanded(
                      flex: 3,
                      child: Center(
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
                              // Text(
                              //   product.subCategory?.title ?? "product",
                              //   style: GoogleFonts.lato(
                              //     textStyle: TextStyle(
                              //         color: const Color(0xff28B0CE),
                              //         fontSize: size.width * 0.055,
                              //         fontWeight: FontWeight.w700),
                              //   ),
                              // ),
                              // SizedBox(height: size.height * 0.005),
                              Text(
                                product.title!,
                                style: TextStyle(
                                    fontSize: size.width * 0.05,
                                    fontWeight: FontWeight.w500),
                              ),
                              SizedBox(height: size.height * 0.007),
                              Text(
                                product.description!,
                                style: TextStyle(fontSize: size.width * 0.035),
                              ),
                              SizedBox(height: size.height * 0.015),
                              Row(
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                          'assets/images/star.svg'),
                                      Text(
                                        '   ${product.rate} (89 reviews)',
                                        style: TextStyle(
                                            fontSize: size.width * 0.035,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: size.width * 0.12),
                                  Row(
                                    children: [
                                      SvgPicture.asset('assets/images/van.svg'),
                                      Text(
                                        AppLocalizations.of(context)
                                            .translate("free delivery"),
                                        style: TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: size.width * 0.035),
                                      )
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: size.height * 0.02),
                              Text(
                                AppLocalizations.of(context).translate("price"),
                                style: TextStyle(fontSize: size.width * 0.04),
                              ),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    isPackaging ==1 ? "${double.parse(product.price!)+ double.parse(product.packaging!)}": "${double.parse(product.price!)}",
                                    style: TextStyle(
                                      fontSize: size.width * 0.045,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: size.width * 0.025),
                                    decoration: const BoxDecoration(
                                      borderRadius:
                                      BorderRadius.all(Radius.circular(4)),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        GestureDetector(
                                          onTap: () => quantityProvider
                                              .decreaseQuantity(theProductID!),
                                          child: Icon(
                                            Icons.remove,
                                            size: size.width * 0.06,
                                            color: Colors.black,
                                          ),
                                        ),
                                        SizedBox(width: size.width * 0.04),
                                        Text(
                                          '$quantity',
                                          style: TextStyle(
                                              fontSize: size.width * 0.05,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(width: size.width * 0.04),
                                        Container(
                                          height: size.width * 0.085,
                                          width: size.width * 0.085,
                                          decoration: const BoxDecoration(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(10)),
                                            color: Color(0xFFC8EDD9),
                                          ),
                                          child: GestureDetector(
                                              onTap: () => quantityProvider
                                                  .increaseQuantity(
                                                  theProductID!),
                                              child: Icon(Icons.add,
                                                  color: Colors.green,
                                                  size: size.width * 0.06)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: size.height * 0.012),
                              // Container(
                              //   padding: EdgeInsets.symmetric(
                              //       vertical: size.height * 0.015,
                              //       horizontal: size.width * 0.1),
                              //   decoration: BoxDecoration(
                              //       borderRadius: BorderRadius.circular(16),
                              //       color: const Color(0xffC29C1D)),
                              //   child: Text(
                              //     '20% OFF DISCOUNT',
                              //     style: GoogleFonts.lato(
                              //       textStyle: TextStyle(
                              //         color: const Color(0xFFFFFFFF),
                              //         fontSize: size.width * 0.035,
                              //         fontWeight: FontWeight.bold,
                              //       ),
                              //     ),
                              //   ),
                              // ),

                              Row(
                                children: [
                                  Checkbox(
                                    value: isPackaging == 1,
                                    onChanged: (value) {
                                      setState(() {
                                        isPackaging = value! ? 1 : 0;
                                        log("$isPackaging");
                                      });
                                    },
                                  ),
                                  Text(
                                    AppLocalizations.of(context).translate("Vacuum Packaging"),
                                    style: TextStyle(fontSize: size.width * 0.035),
                                  ),
                                ],
                              ),


                              const Expanded(child: SizedBox()),
                              // defaultButton(
                              //   icon: Icon(
                              //     size: size.width * 0.065,
                              //     Icons.shopping_cart,
                              //     color: Colors.white,
                              //   ),
                              //   function: () {
                              //     addToCart(product, quantity,isPackaging: isPackaging.toString());
                              //     log("quantity==>>>$quantity");
                              //     log("price==>>>${product.price}");
                              //   },
                              //   text: AppLocalizations.of(context)
                              //       .translate("add to cart"),
                              // ),

                              defaultButton(

                                function: () {
                                  //addToCart(product, quantity,isPackaging: isPackaging.toString());
                                  navigateTo(context, const ReservationDetails());
                                  log("quantity==>>>$quantity");
                                  log("price==>>>${product.price}");
                                },
                                text: AppLocalizations.of(context)
                                    .translate("make_order"),
                              ),
                            ],
                          ),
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