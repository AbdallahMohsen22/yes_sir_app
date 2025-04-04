// screens/rates_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yes_sir/cubits/rates_cubit_worker/rates_cubit_worker.dart';
import 'package:yes_sir/layout/Auth/login.dart';
import 'package:yes_sir/layout/Auth/register.dart';
import 'package:yes_sir/models/rates_model.dart';
import 'package:yes_sir/services/rates_repository.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import 'package:yes_sir/shared/shared/constants.dart';

class RatesWorkerScreen extends StatefulWidget {
  const RatesWorkerScreen({super.key});

  @override
  State<RatesWorkerScreen> createState() => _RatesWorkerScreenState();
}

class _RatesWorkerScreenState extends State<RatesWorkerScreen> {
  final ScrollController _scrollController = ScrollController();
  final Dio dio = Dio();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<RatesCubitWorker>().fetchMoreRates();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;

    return token != null ?
    BlocProvider(
      create: (context) => RatesCubitWorker(
        repository: RatesRepository(dio: dio),
      )..fetchInitialRates(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: worker == true ? kMainColorWorker : kMainColor,
          title: Text(AppLocalizations.of(context).translate("my_rates")),
        ),
        body: BlocConsumer<RatesCubitWorker, RatesStateWorker>(
          listener: (context, state) {},
          builder: (context, state) {
            if (state is RatesInitial || state is RatesLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is RatesLoaded) {
              // Calculate average rating
              double averageRating = 0;
              if (state.rates.isNotEmpty) {
                final totalRatings = state.rates.fold(0, (sum, rate) => sum + rate.rate);
                averageRating = totalRatings / state.rates.length;
              }

              return Column(
                children: [
                  /// Average rating display (Total and length)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  averageRating.toStringAsFixed(1),
                                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Row(
                                  children: List.generate(
                                    5,
                                        (index) => Icon(
                                      index < averageRating.round()
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.amber,
                                      size: 30,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              '${state.rates.length} ${AppLocalizations.of(context).translate("ratings")}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  /// Ratings list
                  Expanded(
                    child: state.rates.isEmpty
                        ? Center(child: Text(AppLocalizations.of(context).translate('no_rates_available')))
                        : RefreshIndicator(
                      onRefresh: () async {
                        context.read<RatesCubitWorker>().fetchInitialRates();
                      },
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: state.rates.length + (state.isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= state.rates.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: CupertinoActivityIndicator(),
                              ),
                            );
                          }

                          final rate = state.rates[index];
                          return RateListItem(rate: rate);
                        },
                      ),
                    ),
                  ),
                ],
              );
            } else if (token == null) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      defaultButton(
                        height: screenHeight * 0.059,
                        width: screenWidth * 0.5,
                        function: () async {
                          navigateTo(context, const ShopLoginScreen());
                        },
                        text: AppLocalizations.of(context)
                            .translate("login"),
                        isUpperCase: true,
                      ),
                      SizedBox(height: screenHeight * 0.015),
                      SizedBox(
                        width: screenWidth * 0.5,
                        height: screenHeight * 0.055,
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                              border:
                              Border.all(color: kMainColor),
                              borderRadius: BorderRadius.circular(
                                  CupertinoContextMenu
                                      .kOpenBorderRadius),
                            ),
                            child: TextButton(
                                onPressed: () {
                                  navigateTo(context, const ShopRegisterScreen());
                                },
                                child: FittedBox(
                                  fit: BoxFit.fill,
                                  child: Text(
                                    AppLocalizations.of(context).translate("create account"),
                                    style: GoogleFonts.poppins(
                                      textStyle: TextStyle(
                                          color: kMainColor,
                                          fontSize: screenWidth * 0.04,
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ))
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    ):
    Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            defaultButton(
              height: screenHeight * 0.059,
              width: screenWidth * 0.5,
              function: () async {
                navigateTo(context, const ShopLoginScreen());
              },
              text: AppLocalizations.of(context)
                  .translate("login"),
              isUpperCase: true,
            ),
            SizedBox(height: screenHeight * 0.015),
            SizedBox(
              width: screenWidth * 0.5,
              height: screenHeight * 0.055,
              child: DecoratedBox(
                  decoration: BoxDecoration(
                    border:
                    Border.all(color: kMainColor),
                    borderRadius: BorderRadius.circular(
                        CupertinoContextMenu
                            .kOpenBorderRadius),
                  ),
                  child: TextButton(
                      onPressed: () {
                        navigateTo(context, const ShopRegisterScreen());
                      },
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: Text(
                          AppLocalizations.of(context).translate("create account"),
                          style: GoogleFonts.poppins(
                            textStyle: TextStyle(
                                color: kMainColor,
                                fontSize: screenWidth * 0.04,
                                fontWeight: FontWeight.w900),
                          ),
                        ),
                      ))
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RateListItem extends StatelessWidget {
  final Rate rate;

  const RateListItem({super.key, required this.rate});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.all(8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  rate.rater.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Row(
                  children: List.generate(
                    5,
                        (index) => Icon(
                      index < rate.rate ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                    ),
                  ),
                ),
              ],
            ),
            if (rate.description != null) ...[
              const SizedBox(height: 8),
              Text(rate.description!),
            ],
          ],
        ),
      ),
    );
  }
}