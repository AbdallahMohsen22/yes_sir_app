import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:shimmer/shimmer.dart';

import '../../../cubits/get_categories_cubit/get_categories_cubit.dart';
import '../../../shared/shared/assets.dart';
import '../../../shared/shared/constants.dart';
import '../../home/widgets/sub_categories_grid.dart';

class CategoriesGrid extends StatefulWidget {
  const CategoriesGrid({super.key});

  @override
  State<CategoriesGrid> createState() => _CategoriesGridState();
}

class _CategoriesGridState extends State<CategoriesGrid> {
  @override
  void initState() {
    final cubit = BlocProvider.of<GetCategoriesCubit>(context);
    if (cubit.state is! GetCategoriesSuccess) {
      cubit.getCategories();
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width > 1200
            ? 6
            : width > 800
                ? 4
                : width > 600
                    ? 3
                    : 2;
        final aspectRatio = width > 600 ? 1.2 : 0.9;

        return BlocBuilder<GetCategoriesCubit, GetCategoriesState>(
          builder: (context, state) {
            if (state is GetCategoriesLoaging) {
              return Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: aspectRatio,
                  ),
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: EdgeInsets.all(constraints.maxWidth * 0.02),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    );
                  },
                ),
              );
            } else if (state is GetCategoriesSuccess) {
              final categories = state.categories.data;
              if (categories == null || categories.isEmpty) {
                return const Center(child: Text('No categories available'));
              }

              return GridView.builder(
                itemCount: categories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  childAspectRatio: aspectRatio,
                  crossAxisCount: crossAxisCount,
                ),
                itemBuilder: (context, index) {
                  int id = categories[index].id!;
                  String subName = categories[index].title_ar!;
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SubCategoriesGrid(
                            subNumber: id,
                            subName: subName,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      alignment: Alignment.center,
                      margin: EdgeInsets.all(constraints.maxWidth * 0.02),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.white, // Background color for the container
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                        Expanded(
                        flex: 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: categories[index].photo ?? "",
                            errorWidget: (context, url, error) {
                              return Icon(Icons.error, size: constraints.maxWidth * 0.05);
                            },
                            fit: BoxFit.cover,
                            width: double.infinity, // Ensure the image takes full width
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                            color: Colors.black.withOpacity(.1), // Background color for the text container
                          ),
                          child: Center(
                            child: Text(
                              language == "en" ? categories[index].title_en! : categories[index].title_ar!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                textStyle: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: constraints.maxWidth * 0.03,
                                    color: Colors.black, // Text color
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      )
                                    ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ],
                  ),
                  ),
                  );
                },
              );
            } else if (state is GetCategoriesFaluire) {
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
      },
    );
  }
}
