import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/layout/home/widgets/categories_list.dart';
import 'package:yes_sir/layout/home/widgets/noti_icon.dart';
import 'package:yes_sir/layout/home/widgets/popular_deals_grid.dart';
import 'package:yes_sir/layout/home/widgets/sliding_item.dart';
import '../../cubits/all_products_cubit/all_products_cubit.dart';
import '../../cubits/search_cubit/search_cubit.dart';
import '../../shared/shared/app_localization.dart';
import '../../shared/shared/components/components.dart';
import '../categories/categories_screen.dart';
import '../notifications_screen/notifications_screen.dart';
import '../search/search_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    context.read<AllProductsCubit>().getAllProducts();
    super.initState();
  }

  String? name;

  @override
  Widget build(BuildContext context) {
    SharedPreferences.getInstance().then((value) {
      if (mounted) {
        setState(() {
          name = value.getString("name");
        });
      }
    });

    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;

    return Scaffold(
      //floatingActionButton: const MovableFloatingButton(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
            child: Column(
              children: [
                // Row(
                //   children: [
                //     Padding(
                //       padding: EdgeInsets.fromLTRB(screenWidth * 0.02, 0, 0, 0),
                //       child: FittedBox(
                //         fit: BoxFit.fill,
                //         child: Text(
                //           AppLocalizations.of(context).translate('hello'),
                //           style: GoogleFonts.lato(
                //             textStyle: TextStyle(
                //               fontSize: screenWidth * 0.045,
                //             ),
                //           ),
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                // ///Name - Notificatio
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Row(
                //       children: [
                //         Padding(
                //           padding:
                //           EdgeInsets.fromLTRB(screenWidth * 0.02, 0, 0, 0),
                //           child: FittedBox(
                //             fit: BoxFit.fill,
                //             child: Text(
                //               name ?? 'Guest',
                //               style: GoogleFonts.poppins(
                //                 textStyle: TextStyle(
                //                   fontSize: screenWidth * 0.06,
                //                   fontWeight: FontWeight.w900,
                //                 ),
                //               ),
                //             ),
                //           ),
                //         ),
                //       ],
                //     ),
                //     GestureDetector(
                //       onTap: () {
                //         navigateTo(context, const NotificationsScreen());
                //       },
                //       child: const NotiIcon(),
                //     ),
                //   ],
                // ),
                //
                // SizedBox(height: screenHeight * 0.012),
                //

                //
                // SizedBox(height: screenHeight * 0.012),

                ///Banners
                SizedBox(
                  height: screenHeight * 0.35, // Adjust height as needed
                  width: double.infinity,
                  child: const SlidingItem(),
                ),

                SizedBox(height: screenHeight * 0.012),
                ///search
                Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: screenWidth * 0.037),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            final allProductsState =
                                context.read<AllProductsCubit>().state;
                            if (allProductsState is AllProductsSuccess) {
                              return BlocProvider(
                                create: (context) => SearchCubit(
                                  products: allProductsState.allProductsModel.data,
                                ),
                                child: const SearchScreen(),
                              );
                            }
                            return const Center(
                                child: Text('No products available.'));
                          },
                        ),
                      );
                    },
                    child: Container(
                      height: screenHeight * 0.06,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EFF3),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(left: screenWidth * 0.025),
                            child: const Icon(
                              Icons.search,
                              size: 30,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.025),
                          Text(
                            'Search',
                            style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: screenWidth * 0.04),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // SizedBox(height: screenHeight * 0.012),
                //
                // ///Categories
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     Text(
                //       AppLocalizations.of(context).translate('categories'),
                //       style: GoogleFonts.lato(
                //         textStyle: TextStyle(
                //           fontWeight: FontWeight.w900,
                //           fontSize: screenWidth * 0.045,
                //         ),
                //       ),
                //     ),
                //     Transform.rotate(
                //       angle: 22,
                //       child: IconButton(
                //         onPressed: () {
                //           navigateAndFinish(context, const CategoriesPage());
                //         },
                //         icon: const Icon(Icons.arrow_back_ios),
                //       ),
                //     ),
                //   ],
                // ),
                // SizedBox(height: screenHeight * 0.01),
                // const CategoriesList(
                //   scrollDirection: Axis.vertical,
                // ),
                // SizedBox(height: screenHeight * 0.02),
                // Align(
                //   alignment: Alignment.centerLeft,
                //   child: Text(
                //     AppLocalizations.of(context).translate('popular deals'),
                //     style: GoogleFonts.lato(
                //       textStyle: TextStyle(
                //         fontWeight: FontWeight.w900,
                //         fontSize: screenWidth * 0.045,
                //       ),
                //     ),
                //   ),
                // ),
                // SizedBox(height: screenHeight * 0.01),
                // const PopularDealsGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}