// screens/rates_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:yes_sir/cubits/rates_cubit_client/rates_cubit_client.dart';
import 'package:yes_sir/models/rates_model.dart';
import 'package:yes_sir/services/rates_repository.dart';
import 'package:yes_sir/shared/shared/app_localization.dart';
import 'package:yes_sir/shared/shared/components/components.dart';
import 'package:yes_sir/shared/shared/constants.dart';

class RatesClientScreen extends StatefulWidget {
  const RatesClientScreen({super.key});

  @override
  State<RatesClientScreen> createState() => _RatesClientScreenState();
}

class _RatesClientScreenState extends State<RatesClientScreen> {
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
      context.read<RatesCubitClient>().fetchMoreRates();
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
    return BlocProvider(
      create: (context) => RatesCubitClient(
        repository: RatesRepository(dio: dio),
      )..fetchInitialRates(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: worker == true ? kMainColorWorker : kMainColor,
          title: Text(AppLocalizations.of(context).translate("my_rates")),
        ),
        body: BlocConsumer<RatesCubitClient, RatesStateClient>(
          listener: (context, state) {
            if (state is RatesError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            if (state is RatesInitial || state is RatesLoading) {
              return const Center(child: CupertinoActivityIndicator());
            } else if (state is RatesLoaded) {
              if (state.rates.isEmpty) {
                return  Center(child: Text(AppLocalizations.of(context).translate('no_rates_available')));
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<RatesCubitClient>().fetchInitialRates();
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
              );
            } else if (state is RatesError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<RatesCubitClient>().fetchInitialRates();
                      },
                      child:  Text(AppLocalizations.of(context).translate('retry')),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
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