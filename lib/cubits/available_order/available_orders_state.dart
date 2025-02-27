part of 'available_orders_cuibt.dart';

@immutable
sealed class AvailableOrdersState {}

final class AvailableOrdersInitial extends AvailableOrdersState {}

final class AvailableOrdersLoading extends AvailableOrdersState {}

final class AvailableOrdersSuccess extends AvailableOrdersState {
  final AvailableOrdersModel availableOrders;
  AvailableOrdersSuccess(this.availableOrders);
}

final class AvailableOrdersFailure extends AvailableOrdersState {
  final String errMessage;
  AvailableOrdersFailure(this.errMessage);
}
