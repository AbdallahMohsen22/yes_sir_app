// cubits/rates/rates_state.dart


part of 'rates_cubit_client.dart';

abstract class RatesStateClient extends Equatable {
  const RatesStateClient();

  @override
  List<Object> get props => [];
}

class RatesInitial extends RatesStateClient {}

class RatesLoading extends RatesStateClient {}

class RatesLoaded extends RatesStateClient {
  final List<Rate> rates;
  final int currentPage;
  final int lastPage;
  final String? nextPageUrl;
  final bool isLoadingMore;
  final String? errorMessage;

  const RatesLoaded({
    required this.rates,
    required this.currentPage,
    required this.lastPage,
    this.nextPageUrl,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  RatesLoaded copyWith({
    List<Rate>? rates,
    int? currentPage,
    int? lastPage,
    String? nextPageUrl,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return RatesLoaded(
      rates: rates ?? this.rates,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      nextPageUrl: nextPageUrl ?? this.nextPageUrl,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object> get props => [
    rates,
    currentPage,
    lastPage,
    isLoadingMore,
    errorMessage ?? '',
  ];
}

class RatesError extends RatesStateClient {
  final String message;

  const RatesError({required this.message});

  @override
  List<Object> get props => [message];
}