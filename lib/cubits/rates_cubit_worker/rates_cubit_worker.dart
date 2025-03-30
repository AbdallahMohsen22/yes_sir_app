// cubits/rates/rates_cubit.dart
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yes_sir/models/rates_model.dart';
import 'package:yes_sir/services/rates_repository.dart';

part 'rates_state_worker.dart';

class RatesCubitWorker extends Cubit<RatesStateWorker> {
  final RatesRepository repository;

  RatesCubitWorker({required this.repository}) : super(RatesInitial());

  Future<void> fetchInitialRates() async {
    try {
      emit(RatesLoading());
      final response = await repository.fetchRatesWorker();
      emit(RatesLoaded(
        rates: response.rates,
        currentPage: response.currentPage,
        lastPage: response.lastPage,
        nextPageUrl: response.nextPageUrl,
      ));
    } catch (e,stackTrace) {
      log(stackTrace.toString());
      log(e.toString());
      emit(RatesError(message: e.toString()));
    }
  }

  Future<void> fetchMoreRates() async {
    final currentState = state;
    if (currentState is RatesLoaded) {
      if (currentState.isLoadingMore || currentState.nextPageUrl == null) return;

      emit(currentState.copyWith(isLoadingMore: true));

      try {
        final response = await repository.fetchRatesWorker(url: currentState.nextPageUrl);
        emit(RatesLoaded(
          rates: [...currentState.rates, ...response.rates],
          currentPage: response.currentPage,
          lastPage: response.lastPage,
          nextPageUrl: response.nextPageUrl,
          isLoadingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(
          isLoadingMore: false,
          errorMessage: e.toString(),
        ));
      }
    }
  }
}