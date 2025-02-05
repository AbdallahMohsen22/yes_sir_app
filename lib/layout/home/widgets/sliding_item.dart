import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yes_sir/shared/shared/components/components.dart';

import '../../../cubits/banners_cubit/banners_cubit.dart';

class SlidingItem extends StatefulWidget {
  const SlidingItem({super.key});

  @override
  State<SlidingItem> createState() => _SlidingItemState();
}

class _SlidingItemState extends State<SlidingItem> {
  final ScrollController _scrollController = ScrollController();
  bool _scrolling = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<BannersCubit>().getBanners();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScrolling();
    });
  }

  void _startScrolling() async {
    while (_scrolling) {
      if (_scrollController.hasClients) {
        if (_scrollController.position.atEdge) {
          if (_scrollController.position.pixels == 0) {
            await _scrollToEnd();
          } else {
            await _scrollToStart();
          }
        } else {
          await _scrollToEnd();
        }
      }
      await Future.delayed(const Duration(seconds: 1)); // Delay between scrolls
    }
  }

  Future<void> _scrollToEnd() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(seconds: 5),
        curve: Curves.linear,
      );
    }
  }

  Future<void> _scrollToStart() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(seconds: 5),
        curve: Curves.linear,
      );
    }
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      setState(() {
        _currentIndex = (_scrollController.offset / 320.w).round();
      });
    }
  }

  @override
  void dispose() {
    _scrolling = false;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;
    return BlocBuilder<BannersCubit, BannersState>(
      builder: (context, state) {
        if (state is BannersLoading) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3, // Simulate 3 shimmer placeholders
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
          return Column(
            children: [
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification notification) {
                    _onScroll();
                    return true;
                  },
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    scrollDirection: Axis.horizontal,
                    itemCount: banners!.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: screenWidth *0.9,
                        //height: 300.h,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CachedNetworkImage(
                                imageUrl: banners[index].photo?.isNotEmpty == true
                                    ? banners[index].photo!
                                    : "",
                                errorWidget: (context, url, error) {
                                  return const Icon(Icons.error);
                                },
                                placeholder: (context, url) {
                                  return const CircularProgressIndicator();
                                },
                                fit: BoxFit.cover,
                              ),
                              // Overlay for text or buttons
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.7),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Indicators
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    banners.length,
                        (index) => Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentIndex == index ? kMainColor : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        } else {
          return const Center(
            child: SizedBox(),
          );
        }
      },
    );
  }
}