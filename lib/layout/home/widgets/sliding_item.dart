import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import '../../../cubits/banners_cubit/banners_cubit.dart';
import 'package:card_swiper/card_swiper.dart';

class SlidingItem extends StatefulWidget {
  const SlidingItem({super.key});

  @override
  State<SlidingItem> createState() => _SlidingItemState();
}

class _SlidingItemState extends State<SlidingItem> {
  @override
  void initState() {
    super.initState();
    context.read<BannersCubit>().getBanners();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BannersCubit, BannersState>(
      builder: (context, state) {
        if (state is BannersLoading) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Container(
                    width: 300.w,
                    height: 200.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
          );
        } else if (state is BannersSuccess) {
          final banners = state.bannersModel.data;
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            child: ClipRRect(
              child: Swiper(
                itemBuilder: (BuildContext context, int index) {
                  return CachedNetworkImage(
                    imageUrl: banners[index].photo?.isNotEmpty == true
                        ? banners[index].photo!
                        : "",
                    errorWidget: (context, url, error) {
                      return const Icon(Icons.error);
                    },
                    placeholder: (context, url) {
                      return const CupertinoActivityIndicator();
                    },
                    fit: BoxFit.cover,
                  );
                },
                itemCount: banners!.length,
                autoplay: true,
                autoplayDelay: 5000, // 5 seconds
                duration: 1000, // 1 second animation duration
                pagination: const SwiperPagination(
                  builder: DotSwiperPaginationBuilder(
                    activeColor: kMainColor, // Use your main color
                    color: Colors.grey,
                    size: 8,
                    activeSize: 8,
                  ),
                ),
                // Swiper configuration
                layout: SwiperLayout.DEFAULT,
                viewportFraction: 1.0,
                scale: 1.0,
                loop: true,
              ),
            ),
          );
        } else {
          return const SizedBox();
        }
      },
    );
  }
}