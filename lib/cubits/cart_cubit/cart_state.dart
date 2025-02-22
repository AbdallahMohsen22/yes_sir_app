part of 'cart_cubit.dart';

abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

class CartInitial extends CartState {}

class CartSuccess extends CartState {
  final List<ServiceModel> services;

  const CartSuccess(this.services);

  @override
  List<Object> get props => [services];
}