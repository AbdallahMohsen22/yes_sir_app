import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../cubits/cart_cubit/cart_cubit.dart';
import '../../cubits/get_sub_products_cubit/get_sub_products_cubit.dart';
import '../../models/one_product_model.dart';
import '../../shared/shared/components/components.dart';
import '../../shared/shared/helper/quantity_provider.dart';
import '../Auth/login.dart';
import '../home/widgets/sub_categories_list.dart';
import '../product_screen/product_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen(
      {required this.subNumber, super.key, required this.catID});
  final String subNumber;
  final int catID;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  Map<String, bool> favoriteStatusMap = {};
  Map<String, int> quantityMap = {};
  @override
  void initState() {
    BlocProvider.of<GetSubProductsCubit>(context)
        .getSubProducts(widget.subNumber);
    super.initState();
  }

  Future<void> _loadFavoriteStatus(String productID) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      favoriteStatusMap[productID] =
          prefs.getBool('favorite_$productID') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final quantityProvider = Provider.of<QuantityProvider>(context);

    return LayoutBuilder(builder: (context, constraints) {
      return BlocBuilder<GetSubProductsCubit, GetSubProductsState>(
        builder: (context, state) {
          if (state is GetSubProductsLoading) {
            return ListView.builder(
              itemCount: 7,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.all(constraints.maxWidth * 0.025),
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Row(
                      children: [
                        Container(
                          height: constraints.maxWidth * 0.26,
                          width: constraints.maxWidth * 0.26,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.grey.shade300,
                          ),
                        ),
                        SizedBox(width: constraints.maxWidth * 0.025),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: constraints.maxHeight * 0.02,
                                width: constraints.maxWidth * 0.4,
                                color: Colors.grey.shade300,
                              ),
                              SizedBox(height: constraints.maxHeight * 0.01),
                              Container(
                                height: constraints.maxHeight * 0.02,
                                width: constraints.maxWidth * 0.2,
                                color: Colors.grey.shade300,
                              ),
                              SizedBox(height: constraints.maxHeight * 0.01),
                              Container(
                                height: constraints.maxHeight * 0.02,
                                width: constraints.maxWidth * 0.3,
                                color: Colors.grey.shade300,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is GetSubProductsSuccess) {
            final subProducts = state.subProducts.data;
            final productsList = subProducts![1];

            return SafeArea(
              child: Scaffold(
                floatingActionButton: const MovableFloatingButton(),
                body: Padding(
                  padding: EdgeInsets.all(constraints.maxWidth * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Icon(
                            Icons.arrow_back_ios,
                            size: constraints.maxWidth * 0.08,
                          )),
                      Expanded(
                          child: SubCategoriesList(subNumber: widget.catID)),
                      Expanded(
                        flex: 5,
                        child: ListView.builder(
                          itemCount: productsList.products!.length,
                          itemBuilder: (context, index) {
                            String productID =
                                productsList.products![index].id.toString();
                            _loadFavoriteStatus(productID);
                            double unitPrice = double.parse(
                                productsList.products![index].price!);
                            int quantity =
                                quantityProvider.getQuantity(productID);
                            double totalPrice = unitPrice * quantity;
                            return Padding(
                              padding:
                                  EdgeInsets.all(constraints.maxWidth * 0.025),
                              child: Row(
                                children: [
                                  Column(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          navigateTo(
                                              context,
                                              ProductScreen(
                                                  productID: productID));
                                        },
                                        child: Container(
                                            height: constraints.maxWidth * 0.26,
                                            width: constraints.maxWidth * 0.26,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: Colors.grey.shade200),
                                              color: Colors.white,
                                            ),
                                            child: Align(
                                                alignment: Alignment.topLeft,
                                                child: CachedNetworkImage(
                                                  imageUrl: productsList
                                                      .products![index].photo!,
                                                  errorWidget:
                                                      (context, url, error) {
                                                    return const Icon(
                                                        Icons.error);
                                                  },
                                                ))),
                                      ),
                                      Container(
                                        width: constraints.maxWidth * 0.26,
                                        padding: EdgeInsets.symmetric(
                                            horizontal:
                                                constraints.maxWidth * 0.025),
                                        decoration: const BoxDecoration(
                                          borderRadius: BorderRadius.only(
                                              bottomLeft: Radius.circular(16),
                                              bottomRight: Radius.circular(16)),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            GestureDetector(
                                              onTap: () => quantityProvider
                                                  .decreaseQuantity(productID),
                                              child: Container(
                                                width:
                                                    constraints.maxWidth * 0.08,
                                                height:
                                                    constraints.maxWidth * 0.08,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  color: kMainColor,
                                                ),
                                                child: Icon(Icons.remove,
                                                    size: constraints.maxWidth *
                                                        0.04,
                                                    color: Colors.white),
                                              ),
                                            ),
                                            Text(
                                              '$quantity',
                                              style: TextStyle(
                                                  fontSize:
                                                      constraints.maxWidth *
                                                          0.04,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            GestureDetector(
                                                onTap: () => quantityProvider
                                                    .increaseQuantity(
                                                        productID),
                                                child: Container(
                                                  width: constraints.maxWidth *
                                                      0.08,
                                                  height: constraints.maxWidth *
                                                      0.08,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                    color: kMainColor,
                                                  ),
                                                  child: Icon(Icons.add,
                                                      color: Colors.white,
                                                      size:
                                                          constraints.maxWidth *
                                                              0.04),
                                                )),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: constraints.maxWidth * 0.025),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          productsList
                                                  .products![index].myTitle ??
                                              'No title',
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.lato(
                                            textStyle: TextStyle(
                                              fontSize:
                                                  constraints.maxWidth * 0.045,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                            height:
                                                constraints.maxHeight * 0.005),
                                        Row(
                                          children: [
                                            Text(
                                              "\$ $totalPrice",
                                              style: GoogleFonts.poppins(
                                                textStyle: TextStyle(
                                                  fontSize:
                                                      constraints.maxWidth *
                                                          0.04,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                                width: constraints.maxWidth *
                                                    0.02),
                                            Text(
                                              "\$ 8.0",
                                              style: GoogleFonts.poppins(
                                                textStyle: TextStyle(
                                                  decoration: TextDecoration
                                                      .lineThrough,
                                                  color:
                                                      const Color(0xFFBFC9DA),
                                                  fontSize:
                                                      constraints.maxWidth *
                                                          0.04,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Icon(Icons.label,
                                                color: const Color(0xFFC29C1D),
                                                size: constraints.maxWidth *
                                                    0.06),
                                            SizedBox(
                                                width: constraints.maxWidth *
                                                    0.02),
                                            Expanded(
                                              child: Text(
                                                'Disc. 10%Off',
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.lato(
                                                  textStyle: TextStyle(
                                                    color:
                                                        const Color(0xFFC29C1D),
                                                    fontSize:
                                                        constraints.maxWidth *
                                                            0.035,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => addToCart(
                                                context,
                                                productsList.products![index],
                                                quantity,
                                              ),
                                              child: Container(
                                                width:
                                                    constraints.maxWidth * 0.15,
                                                height:
                                                    constraints.maxWidth * 0.15,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(15),
                                                  color: kMainColor,
                                                ),
                                                child: Icon(
                                                  Icons.shopping_cart,
                                                  color: Colors.white,
                                                  size: constraints.maxWidth *
                                                      0.08,
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else if (state is GetSubProductsFaluire) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/images/no-signal.png",
                      height: constraints.maxHeight * 0.15),
                  SizedBox(height: constraints.maxHeight * 0.02),
                  Text(
                    "There was an error please tryagain later or check your internet connection ❗",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: const Color(0xffF54D40),
                        fontSize: constraints.maxWidth * 0.045,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No products found'));
          }
        },
      );
    });
  }
}

void addToCart(BuildContext context, dynamic product, int quantity) async {
  bool isSignInDone = await SharedPreferences.getInstance()
      .then((prefs) => prefs.getBool("IsSignInDone") ?? false);

  if (!isSignInDone) {
    navigateTo(context, const ShopLoginScreen());
    return;
  }

  final cartProduct = ProductModel(
    status: true,
    data: Data(
      id: product.id,
      myTitle: product.myTitle,
      title: product.myTitle,
      photo: product.photo,
      price: product.price,
      quantity: quantity,
    ),
  );

  context.read<CartCubit>().addProduct(cartProduct);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${product.myTitle} added to cart'),
      duration: const Duration(seconds: 1),
    ),
  );
}
