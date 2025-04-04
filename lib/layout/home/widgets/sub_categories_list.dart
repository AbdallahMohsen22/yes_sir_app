import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';

import '../../../cubits/get_sub_categories_cubit/get_sub_categories_cubit.dart';
import '../../../shared/shared/assets.dart';
import '../../../shared/shared/components/components.dart';
import '../../../shared/shared/constants.dart';
import '../../all_products/products_screen.dart';
import 'categories_list.dart'; // Import Shimmer

class SubCategoriesList extends StatefulWidget {
  const SubCategoriesList({super.key, required this.subNumber, this.subName});

  final int subNumber;
  final String? subName;

  @override
  State<SubCategoriesList> createState() => _SubCategoriesListState();
}

class _SubCategoriesListState extends State<SubCategoriesList> {
  @override
  void initState() {
    BlocProvider.of<GetSubCategoriesCubit>(context)
        .getSubCategoreis(widget.subNumber, city_id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return BlocBuilder<GetSubCategoriesCubit, GetSubCategoriesState>(
      builder: (context, state) {
        if (state is GetSubCategoriesLoading) {
          // استخدام Shimmer بدلاً من مؤشر التحميل
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: GridView.builder(
              itemCount: 6, // تحديد عدد العناصر الوهمية أثناء التحميل
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2),
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.all(10),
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
          final catID = state.subCategories.data!.id;
          if (subCategories!.isEmpty) {
            return const Scaffold(
              body: Center(
                child: Text('No subcategories available at the moment'),
              ),
            );
          }

          return Scaffold(
            body: SizedBox(
              height: height * 0.1,
              // width: width * 0.5,
              child: ListView.builder(
                itemCount: subCategories.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      navigateTo(
                          context,
                          ProductsScreen(
                            subNumber: subCategories[index].id.toString(),
                            catID: catID!,
                          ));
                    },
                    child: Container(
                      alignment: Alignment.center,
                      height: height * 0.1,
                      width: width * 0.2,
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        //color: caterogyItem[index].color,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        textAlign: TextAlign.center,
                        subCategories[index].titleAr!,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        } else if (state is GetSubCategoriesFaluire) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(AppAssets.noSignal, height: 100),
                const SizedBox(
                  height: 16,
                ),
                const Center(
                  child: Text(
                    textAlign: TextAlign.center,
                    "Please try again later❗",
                    style: TextStyle(
                        color: Color(0xffF54D40),
                        fontSize: 18,
                        fontWeight: FontWeight.w500),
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
