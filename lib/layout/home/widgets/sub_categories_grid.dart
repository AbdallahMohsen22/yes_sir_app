import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yes_sir/layout/Auth/login.dart';
import 'package:yes_sir/layout/cart/cart_screen.dart';
import 'package:yes_sir/models/sub_categories.dart';
import 'package:yes_sir/provider/cart_provider.dart';
import '../../../cubits/get_sub_categories_cubit/get_sub_categories_cubit.dart';
import '../../../shared/shared/app_colors.dart';
import '../../../shared/shared/app_localization.dart';
import '../../../shared/shared/assets.dart';
import '../../../shared/shared/components/components.dart';
import '../../../shared/shared/constants.dart';
import '../../../shared/shared/shared_constants.dart';
import '../../product_screen/product_screen.dart';
import 'package:provider/provider.dart';
import 'package:yes_sir/models/one_service_model.dart';

class SubCategoriesGrid extends StatefulWidget {
  const SubCategoriesGrid({this.subNumber, this.subName, super.key});

  final int? subNumber;
  final String? subName;

  @override
  State<SubCategoriesGrid> createState() => _SubCategoriesGridState();
}

class _SubCategoriesGridState extends State<SubCategoriesGrid> {
  int? theCategoryNumber;
  int? selectedSubCategoryId;
  List<Services>? selectedSubCategoryServices;
  Map<int, int> quantities = {}; // Track quantities for each service

  Future<void> determineCategoryNumber() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (widget.subNumber != null) {
        theCategoryNumber = widget.subNumber;
      } else if (prefs.containsKey('category_id_from_notis_screen')) {
        theCategoryNumber = prefs.getInt('category_id_from_notis_screen');
      } else if (prefs.containsKey('category_id')) {
        theCategoryNumber = prefs.getInt('category_id');
      } else {
        theCategoryNumber = null;
      }
    });

    if (theCategoryNumber != null) {
      triggerCategoriesCubit();
    } else {
      print('Error: Unable to determine category Number.');
    }
  }

  void triggerCategoriesCubit() {
    BlocProvider.of<GetSubCategoriesCubit>(context)
        .getSubCategoreis(theCategoryNumber!, city_id ?? 1);
  }

  void onSubCategorySelected(int subCategoryId, List<Services> services) {
    setState(() {
      selectedSubCategoryId = subCategoryId;
      selectedSubCategoryServices = services;
    });
  }

  void updateQuantity(int serviceId, int change) {
    setState(() {
      quantities[serviceId] = (quantities[serviceId] ?? 1) + change;
      if (quantities[serviceId]! < 1) {
        quantities[serviceId] = 1; // Ensure quantity is always >= 1
      }
    });
  }

  void addToCart(ServiceData service, int quantity, double price) async {
    bool isSignInDone = await SharedPreferences.getInstance()
        .then((prefs) => prefs.getBool("IsSignInDone") ?? false);

    if (!isSignInDone) {
      navigateTo(context, const ShopLoginScreen());
      Constants.showToast(
        msg: AppLocalizations.of(context).translate("login_first"),
        gravity: ToastGravity.BOTTOM,
        color: AppColors.red,
      );
      return;
    }

    // Calculate the total price
   // double totalPrice = price * quantity;

    // Create a new ServiceData object with the correct price and quantity
    final serviceData = ServiceData(
      id: service.id,
      photo: service.photo,
      titleAr: service.titleAr,
      titleEn: service.titleEn,
      quantity: quantity,
      price: price.toInt(), // Ensure price is set correctly
      cities: service.cities, // Pass the cities if needed
      tradeId: service.tradeId
    );

    final cartProduct = ServiceModel(
      status: true,
      data: serviceData,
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
  void initState() {
    determineCategoryNumber();
    removeCategoryNotificationID();
    log("token===>>$token");
    super.initState();
  }

  Future<void> removeCategoryNotificationID() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('category_id');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    return BlocBuilder<GetSubCategoriesCubit, GetSubCategoriesState>(
      builder: (context, state) {
        if (state is GetSubCategoriesLoading) {
          return Scaffold(
            // appBar: AppBar(
            //   backgroundColor: kMainColor,
            //   title: FittedBox(
            //     fit: BoxFit.scaleDown,
            //     child: Shimmer.fromColors(
            //       baseColor: Colors.grey[300]!,
            //       highlightColor: Colors.grey[100]!,
            //       child: Container(
            //         width: 150,
            //         height: 25,
            //         color: Colors.white,
            //       ),
            //     ),
            //   ),
            //   leading: IconButton(
            //     icon: const Icon(Icons.arrow_back_ios_new),
            //     onPressed: () => Navigator.pop(context),
            //   ),
            // ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            width: 120,
                            height: 20,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  SizedBox(
                    height: screenHeight * 0.20,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: screenWidth * 0.12,
                                  backgroundColor: Colors.grey[300],
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                Container(
                                  width: 60,
                                  height: 10,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            width: 100,
                            height: 20,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    itemCount: 3,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1,
                      childAspectRatio: 5.r,
                      crossAxisSpacing: screenWidth * 0.04,
                      mainAxisSpacing: screenWidth * 0.04,
                    ),
                    itemBuilder: (context, index) {
                      return Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Container(
                                width: 50,
                                height: 20,
                                color: Colors.white,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(.1),
                                    borderRadius: BorderRadius.circular(20)
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 30,
                                      height: 30,
                                      color: Colors.white,
                                    ),
                                    Container(
                                      width: 30,
                                      height: 20,
                                      color: Colors.white,
                                    ),
                                    Container(
                                      width: 30,
                                      height: 30,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 100,
                                      height: 15,
                                      color: Colors.white,
                                    ),
                                    SizedBox(height: screenHeight * 0.01),
                                    Container(
                                      width: 60,
                                      height: 12,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

          );
        } else if (state is GetSubCategoriesSuccess) {
          final subCategories = state.subCategories.data!.categories;
          final services = state.subCategories.data!.services;
          //final catID = state.subCategories.data!.id;

          if (subCategories!.isEmpty) {
            return Scaffold(
              appBar: AppBar(
                backgroundColor: kMainColor,
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.subName ?? "",
                    style: GoogleFonts.lato(
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 25,
                        fontFamily: 'SF UI Font',
                      ),
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body:  Center(
                child: Text(AppLocalizations.of(context).translate('services_not_found_now')),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              backgroundColor: kMainColor,
              title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.subName ?? "",
                  style: GoogleFonts.lato(
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 25,
                      fontFamily: 'SF UI Font',
                    ),
                  ),
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context).translate('sub_categories'),
                          style: GoogleFonts.lato(
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: screenWidth * 0.045,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  SizedBox(
                    height: screenHeight * 0.20,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: subCategories.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: InkWell(
                            onTap: () {
                              onSubCategorySelected(
                                subCategories[index].id!,
                                subCategories[index].services ?? [],
                              );
                            },
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: screenWidth * 0.12,
                                  backgroundColor: Colors.grey.shade300,
                                  child: ClipOval(
                                    child: CachedNetworkImage(
                                      imageUrl: subCategories[index].photo ?? '',
                                      placeholder: (context, url) =>
                                      const CupertinoActivityIndicator(
                                        color: Colors.blueAccent,
                                      ),
                                      errorWidget: (context, url, error) => Icon(
                                        Icons.error,
                                        size: screenWidth * 0.12,
                                        color: Colors.grey,
                                      ),
                                      width: screenWidth * 0.12 * 2,
                                      height: screenWidth * 0.12 * 2,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.01),
                                Text(
                                  language == "en" ? subCategories[index].titleEn! : subCategories[index].titleAr!,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.035,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context).translate('services'),
                          style: GoogleFonts.lato(
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: screenWidth * 0.045,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selectedSubCategoryServices != null)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.all(screenWidth * 0.04),
                          itemCount: selectedSubCategoryServices!.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                            childAspectRatio: 5.r,
                            crossAxisSpacing: screenWidth * 0.04,
                            mainAxisSpacing: screenWidth * 0.04,
                          ),
                          itemBuilder: (context, index) {
                            final service = selectedSubCategoryServices![index];
                            String price = 'No Price';
                            if (service.price != null) {
                              price = service.price?.toString() ?? 'No Price';
                            }
                            int quantity = quantities[service.id!] ?? 1;
                            double totalPrice = double.tryParse(price)! * quantity;

                            return InkWell(
                              onTap: () {
                                navigateTo(
                                  context,
                                  ProductScreen(serviceID: service.id!.toString()),
                                );
                              },
                              child: Padding(
                                padding: EdgeInsets.all(screenWidth * 0.003),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        //final cartProvider = Provider.of<CartProvider>(context, listen: false);

                                        // Retrieve the price from the service
                                        double price = double.tryParse(service.price?.toString() ?? '0') ?? 0.0;

                                        // Create the ServiceData object
                                        final serviceData = ServiceData(
                                            id: service.id,
                                            titleAr: service.titleAr,
                                            photo: service.photo,
                                            quantity: quantity,
                                            price: price.toInt(), // Pass the price
                                            tradeId: service.tradeId
                                        );

                                        // Add to cart
                                        addToCart(serviceData, quantity, price);

                                        // Log the quantity and price
                                        log("quantity==>>>$quantity");
                                        log("price==>>>${price}");
                                      },
                                      child: Text(AppLocalizations.of(context).translate("add"),
                                        style: TextStyle(fontSize: 18.sp,fontWeight: FontWeight.bold,color: Colors.blue),),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                          color: Colors.grey.withOpacity(.1),
                                          borderRadius: BorderRadius.circular(20)
                                      ),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            onPressed: () => updateQuantity(service.id!, -1),
                                            icon: Icon(Icons.remove,
                                                size: screenWidth * 0.06),
                                          ),
                                          Text('$quantity',
                                              style: TextStyle(fontSize: screenWidth * 0.04)),
                                          IconButton(
                                            onPressed: () => updateQuantity(service.id!, 1),
                                            icon: Icon(Icons.add,
                                                size: screenWidth * 0.06),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            language == "en" ? service.titleEn ?? "No Title": service.titleAr ?? "No Title",
                                            style: TextStyle(
                                              fontSize: screenWidth * 0.035,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: screenHeight * 0.001),
                                          Text(
                                            "$totalPrice ${currency ?? ""}",
                                            style: TextStyle(
                                              color: Colors.amber,
                                              fontSize: screenWidth * 0.035,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      if (services != null && services.isNotEmpty && selectedSubCategoryServices == null)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.all(screenWidth * 0.04),
                          itemCount: services.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                            childAspectRatio: 5.r,
                            crossAxisSpacing: screenWidth * 0.04,
                            mainAxisSpacing: screenWidth * 0.04,
                          ),
                          itemBuilder: (context, index) {
                            final service = services[index];
                            String price = 'No Price';
                            if (service.price != null) {
                              price = service.price?.toString() ?? 'No Price';
                            }
                            int quantity = quantities[service.id!] ?? 1;
                            double totalPrice = double.tryParse(price)! * quantity;

                            return InkWell(
                              onTap: () {
                                navigateTo(
                                  context,
                                  ProductScreen(serviceID: service.id!.toString()),
                                );
                              },
                              child: Padding(
                                padding: EdgeInsets.all(screenWidth * 0.02),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        //final cartProvider = Provider.of<CartProvider>(context, listen: false);

                                        // Retrieve the price from the service
                                        double price = double.tryParse(service.price?.toString() ?? '0') ?? 0.0;

                                        // Create the ServiceData object
                                        final serviceData = ServiceData(
                                          id: service.id,
                                          titleAr: service.titleAr,
                                          titleEn: service.titleEn,
                                          photo: service.photo,
                                          quantity: quantity,
                                          price: price.toInt(), // Pass the price
                                          tradeId: service.tradeId,
                                        );

                                        // Add to cart
                                        addToCart(serviceData, quantity, price);

                                        // Log the quantity and price
                                        log("quantity==>>>$quantity");
                                        log("price==>>>${price}");
                                      },
                                      child: Text(AppLocalizations.of(context).translate("add"),
                                      style: TextStyle(fontSize: 18.sp,fontWeight: FontWeight.bold,color: Colors.blue),),
                                    ),
                                    Container(
                                      decoration: BoxDecoration(
                                          color: Colors.grey.withOpacity(.1),
                                          borderRadius: BorderRadius.circular(20)
                                      ),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            onPressed: () => updateQuantity(service.id!, -1),
                                            icon: Icon(Icons.remove,
                                                size: screenWidth * 0.06),
                                          ),
                                          Text('$quantity',
                                              style: TextStyle(fontSize: screenWidth * 0.04)),
                                          IconButton(
                                            onPressed: () => updateQuantity(service.id!, 1),
                                            icon: Icon(Icons.add,
                                                size: screenWidth * 0.06),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            language == "en" ? service.titleEn ?? "No Title": service.titleAr ?? "No Title",
                                            style: TextStyle(
                                              fontSize: screenWidth * 0.035,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: screenHeight * 0.001),
                                          Text(
                                            "$totalPrice ${currency ?? ""}",
                                            style: TextStyle(
                                              color: Colors.amber,
                                              fontSize: screenWidth * 0.035,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),

                  // if (services!.isEmpty)
                  //   Center(
                  //     child: Text(AppLocalizations.of(context).translate("no_services_available_now")),
                  //   ),
                ],
              ),
            ),
            // Add the "CheckOut" button here
            bottomSheet: Padding(
              padding: EdgeInsets.only(bottom: 30.h,right: 30.h,left: 50.h,),
              child: Row(
                children: [
                  Expanded(
                    flex: 7,
                    child: defaultButton(
                      function: () {
                        navigateTo(
                          context,
                          const CartScreen(),
                        );
                      },
                      text: AppLocalizations.of(context).translate('CheckOut'),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is GetSubCategoriesFaluire) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(AppAssets.noSignal, height: 100),
                SizedBox(height: 16.h),
                const Text(
                  "Please try again later❗",
                  style: TextStyle(
                    color: Color(0xffF54D40),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        } else {
          return const Center(child: Text('No categories found'));
        }
      },
    );
  }
}