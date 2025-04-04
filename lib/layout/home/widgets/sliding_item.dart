import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yes_sir/shared/shared/assets.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import '../../../cubits/banners_cubit/banners_cubit.dart';
import 'package:card_swiper/card_swiper.dart';

class SlidingItem extends StatefulWidget {
  const SlidingItem({super.key});

  @override
  State<SlidingItem> createState() => _SlidingItemState();
}

class _SlidingItemState extends State<SlidingItem> {
  final List<String> staticBannerImages = [
    AppAssets.banner1,
    AppAssets.banner2,
    AppAssets.banner3,
  ];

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
          return _buildShimmerLoading();
        } else if (state is BannersSuccess) {
          final banners = state.bannersModel.data;
          if (banners == null || banners.isEmpty) {
            return _buildStaticBanners();
          }
          return _buildBannerSwiper(banners);
        } else {
          // For BannersFailure or any other state
          return _buildStaticBanners();
        }
      },
    );
  }

  Widget _buildShimmerLoading() {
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
  }

  Widget _buildBannerSwiper(List<dynamic> banners) {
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
                return _buildStaticBannerItem(index % staticBannerImages.length);
              },
              placeholder: (context, url) {
                return const Center(child: CupertinoActivityIndicator());
              },
              fit: BoxFit.cover,
            );
          },
          itemCount: banners.length,
          autoplay: true,
          autoplayDelay: 5000,
          duration: 1000,
          pagination: const SwiperPagination(
            builder: DotSwiperPaginationBuilder(
              activeColor: kMainColor,
              color: Colors.grey,
              size: 8,
              activeSize: 8,
            ),
          ),
          layout: SwiperLayout.DEFAULT,
          viewportFraction: 1.0,
          scale: 1.0,
          loop: true,
        ),
      ),
    );
  }

  Widget _buildStaticBanners() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.35,
      child: Swiper(
        itemBuilder: (BuildContext context, int index) {
          return _buildStaticBannerItem(index);
        },
        itemCount: staticBannerImages.length,
        autoplay: true,
        autoplayDelay: 5000,
        duration: 1000,
        pagination: const SwiperPagination(
          builder: DotSwiperPaginationBuilder(
            activeColor: kMainColor,
            color: Colors.grey,
            size: 8,
            activeSize: 8,
          ),
        ),
        layout: SwiperLayout.DEFAULT,
        viewportFraction: 1.0,
        scale: 1.0,
        loop: true,
      ),
    );
  }

  Widget _buildStaticBannerItem(int index) {
    return Image.asset(
      staticBannerImages[index % staticBannerImages.length],
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[200],
          child: const Center(
            child: Icon(Icons.image_not_supported, size: 50),
          ),
        );
      },
    );
  }
}