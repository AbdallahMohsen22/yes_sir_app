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
  final int? total;

  const RatesLoaded({
    required this.rates,
    required this.currentPage,
    required this.lastPage,
    this.nextPageUrl,
    this.isLoadingMore = false,
    this.errorMessage,
    this.total,
  });

  RatesLoaded copyWith({
    List<Rate>? rates,
    int? currentPage,
    int? total,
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
      total: total ?? this.total
    );
  }

  @override
  List<Object> get props => [
    rates,
    currentPage,
    total ?? 0,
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