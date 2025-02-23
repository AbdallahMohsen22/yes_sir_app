import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yes_sir/models/sub_categories.dart';
import '../../../cubits/get_sub_categories_cubit/get_sub_categories_cubit.dart';
import '../../../shared/shared/app_localization.dart';
import '../../../shared/shared/components/components.dart';
import '../../../shared/shared/constants.dart';
import '../../product_screen/product_screen.dart';

class SubCategoriesGrid extends StatefulWidget {
  const SubCategoriesGrid({this.subNumber, this.subName, super.key});

  final int? subNumber;
  final String? subName;

  @override
  State<SubCategoriesGrid> createState() => _SubCategoriesGridState();
}

class _SubCategoriesGridState extends State<SubCategoriesGrid> {
  int? theCategoryNumber;
  int? selectedSubCategoryId; // Track the selected subcategory
  List<Services>? selectedSubCategoryServices; // Track services of the selected subcategory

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
        .getSubCategoreis(theCategoryNumber!, city_id);
  }

  void onSubCategorySelected(int subCategoryId, List<Services> services) {
    setState(() {
      selectedSubCategoryId = subCategoryId;
      selectedSubCategoryServices = services;
    });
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
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: GridView.builder(
              padding: EdgeInsets.all(screenWidth * 0.04),
              itemCount: 6,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1,
                crossAxisSpacing: screenWidth * 0.04,
                mainAxisSpacing: screenWidth * 0.04,
              ),
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(16),
                  ),
                );
              },
            ),
          );
        } else if (state is GetSubCategoriesSuccess) {
          final subCategories = state.subCategories.data!.categories;
          final services = state.subCategories.data!.services;
          final catID = state.subCategories.data!.id;

          if (subCategories!.isEmpty) {
            return Scaffold(
              appBar: AppBar(),
              body: const Center(
                child: Text('No categories available at the moment'),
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
                  /// Sub Categories Section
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
                                  subCategories[index].title_ar!,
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
                  /// Display services of the selected subcategory
                  if (selectedSubCategoryServices != null)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.all(screenWidth * 0.04),
                            itemCount: selectedSubCategoryServices!.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1, // Adjust the number of columns
                              childAspectRatio: 0.8, // Adjust the aspect ratio
                              crossAxisSpacing: screenWidth * 0.04,
                              mainAxisSpacing: screenWidth * 0.04,
                            ),
                            itemBuilder: (context, index) {
                              final service = selectedSubCategoryServices![index];
                              String price = 'No Price'; // Default value
                              if (service.cities != null && service.cities!.isNotEmpty) {
                                price = service.cities![0].price?.toString() ?? 'No Price';
                              }

                              return InkWell(
                                onTap: () {
                                  navigateTo(
                                    context,
                                    ProductScreen(serviceID: service.id!.toString()),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      width: 1,
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(16),
                                          child: CachedNetworkImage(
                                            imageUrl: service.photo ?? '',
                                            placeholder: (context, url) => Shimmer.fromColors(
                                              baseColor: Colors.grey[300]!,
                                              highlightColor: Colors.grey[100]!,
                                              child: Container(),
                                            ),
                                            errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.all(screenWidth * 0.02),
                                        child: Column(
                                          children: [
                                            Text(
                                              service.title_ar ?? "No Title",
                                              style: TextStyle(
                                                fontSize: screenWidth * 0.035,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(height: screenHeight * 0.01),
                                            Text(
                                              "\$ $price",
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
                    ),

                  /// Services Section
                  if (services != null && services.isNotEmpty && selectedSubCategoryServices == null)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        itemCount: services.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1, // Adjust the number of columns
                          childAspectRatio: 0.8, // Adjust the aspect ratio
                          crossAxisSpacing: screenWidth * 0.04,
                          mainAxisSpacing: screenWidth * 0.04,
                        ),
                        itemBuilder: (context, index) {
                          final service = services[index];
                          String price = 'No Price'; // Default value
                          if (service.cities != null && service.cities!.isNotEmpty) {
                            price = service.cities![0].price?.toString() ?? 'No Price';
                          }

                          return InkWell(
                            onTap: () {
                              navigateTo(
                                context,
                                ProductScreen(serviceID: service.id!.toString()),
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  width: 1,
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    flex: 5,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: CachedNetworkImage(
                                        imageUrl: service.photo ?? '',
                                        placeholder: (context, url) => Shimmer.fromColors(
                                          baseColor: Colors.grey[300]!,
                                          highlightColor: Colors.grey[100]!,
                                          child: Container(),
                                        ),
                                        errorWidget: (context, url, error) =>
                                        const Icon(Icons.error),
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(screenWidth * 0.02),
                                    child: Column(
                                      children: [
                                        Text(
                                          service.title_ar ?? "No Title",
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.035,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: screenHeight * 0.01),
                                        Text(
                                          "\$ $price",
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
                    ),

                  if (services!.isEmpty)
                    Center(
                      child: Text(AppLocalizations.of(context).translate("no_services_available_now")),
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
                Image.asset("assets/images/no-signal.png", height: 100),
                const SizedBox(height: 16),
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