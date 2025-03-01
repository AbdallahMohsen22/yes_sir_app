import 'package:equatable/equatable.dart';

abstract class CancelOrderState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CancelOrderInitial extends CancelOrderState {}

class CancelOrderLoading extends CancelOrderState {}

class CancelOrderSuccess extends CancelOrderState {
  final Map<String, dynamic> response;

  CancelOrderSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class CancelOrderFailure extends CancelOrderState {
  final String error;

  CancelOrderFailure(this.error);

  @override
  List<Object?> get props => [error];
}
