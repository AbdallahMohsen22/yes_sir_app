import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yes_sir/layout/home/widgets/sub_categories_grid.dart';
import 'package:yes_sir/shared/shared/assets.dart';
import 'package:yes_sir/shared/shared/constants.dart';

import '../../../cubits/get_categories_cubit/get_categories_cubit.dart';

class CategoriesList extends StatefulWidget {
  const CategoriesList({super.key, required this.scrollDirection});
  final Axis scrollDirection;

  @override
  State<CategoriesList> createState() => _CategoriesListState();
}

class _CategoriesListState extends State<CategoriesList> {
  final List<CaterogyItem> staticCategories = [
    CaterogyItem("45 Item", AppAssets.carpenter, "نجار",
        const Color.fromRGBO(72, 188, 213, 1), "fruits", '1'),
    CaterogyItem("45 Item", AppAssets.plumber, "سباك",
        const Color(0xff14AA87), "fish", '2'),
    CaterogyItem("45 Item", AppAssets.electrician, "كهربائي",
        const Color(0xffA131AD), "chicken", '3'),
    CaterogyItem("45 Item", AppAssets.blackSmith, "حداد",
        const Color(0xffAE7156), "pizza", '4'),
    CaterogyItem("45 Item", AppAssets.painter, "دهان",
        const Color(0xff1BBC5B), "bakery", '5'),
    CaterogyItem("45 Item", AppAssets.mason, "بناء",
        const Color(0xffE55275), "dairy", '6'),
    CaterogyItem("45 Item", AppAssets.mechanic, "ميكانيكي",
        const Color(0xffEC952E), "mushroom", '7'),
    CaterogyItem("45 Item", AppAssets.welder, "لحام",
        const Color(0xff2D63CD), "vegetables", '8'),
    CaterogyItem("45 Item", AppAssets.tailor, "خياط",
        const Color(0xff2D63CD), "vegetables", '9'),
    CaterogyItem("45 Item", AppAssets.glassworker, "زجاجي",
        const Color(0xff2D63CD), "vegetables", '10'),
  ];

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
    final size = MediaQuery.of(context).size;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return BlocBuilder<GetCategoriesCubit, GetCategoriesState>(
      builder: (context, state) {
        if (state is GetCategoriesLoaging) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                childAspectRatio: isPortrait ? 0.6 : 0.8,
                crossAxisCount: isPortrait ? 3 : 6,
                mainAxisSpacing: size.height * 0.001,
                crossAxisSpacing: size.width * 0.01,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              scrollDirection: widget.scrollDirection,
              itemCount: 8,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.all(size.width * 0.02),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: size.height * 0.1,
                        width: size.width * 0.25,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      SizedBox(height: size.height * 0.01),
                      Container(
                        height: size.height * 0.02,
                        width: size.width * 0.15,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: size.height * 0.005),
                      Container(
                        height: size.height * 0.02,
                        width: size.width * 0.2,
                        color: Colors.grey[300],
                      ),
                    ],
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
          if ((categories.isEmpty)) {
            return const Center(child: Text('No categories found'));
          }

          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              childAspectRatio: isPortrait ? 0.7 : 0.9,
              crossAxisCount: isPortrait ? 4 : 6,
              mainAxisSpacing: size.height * 0.002,
              crossAxisSpacing: size.width * 0.003,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            scrollDirection: widget.scrollDirection,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SubCategoriesGrid(
                        subNumber: category.id!,
                        subName: language =="en" ? category.title_en ?? '': category.title_ar ?? '',
                      ),
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: size.height * 0.045,
                      backgroundColor: Colors.transparent,
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: category.photo ?? "",
                          height: size.height * 0.09,
                          width: size.height * 0.09,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) {
                            return Icon(Icons.error, size: size.width * 0.05);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.002),
                    Text(
                      language == "en" ? category.title_en ?? 'category': category.title_ar ?? 'category',
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: size.width * 0.03,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else if (state is GetCategoriesFaluire) {
          // Display static categories when there's a failure
          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              childAspectRatio: isPortrait ? 0.7 : 0.9,
              crossAxisCount: isPortrait ? 4 : 6,
              mainAxisSpacing: size.height * 0.002,
              crossAxisSpacing: size.width * 0.003,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            scrollDirection: widget.scrollDirection,
            itemCount: staticCategories.length,
            itemBuilder: (context, index) {
              final category = staticCategories[index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SubCategoriesGrid(
                        subNumber: int.parse(category.categoryNumber),
                        subName: category.caterogyName,
                      ),
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: size.height * 0.045,
                      backgroundColor: Colors.transparent,
                      child: ClipOval(
                        child: Image.asset(
                          category.caterogyIcon,
                          height: size.height * 0.09,
                          width: size.height * 0.09,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.002),
                    Text(
                      category.caterogyName,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: size.width * 0.03,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return const Center(child: Text('No categories found'));
        }
      },
    );
  }
}

class CaterogyItem {
  String caterogyName, caterogyCount, caterogyIcon, screenName, categoryNumber;
  Color color;
  CaterogyItem(this.caterogyCount, this.caterogyIcon, this.caterogyName,
      this.color, this.screenName, this.categoryNumber);
}