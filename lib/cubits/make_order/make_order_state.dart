import 'package:equatable/equatable.dart';

abstract class OrderState extends Equatable {
  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrderSuccess extends OrderState {
  final Map<String, dynamic> response;

  OrderSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class OrderFailure extends OrderState {
  final String error;

  OrderFailure(this.error);

  @override
  List<Object?> get props => [error];
}
