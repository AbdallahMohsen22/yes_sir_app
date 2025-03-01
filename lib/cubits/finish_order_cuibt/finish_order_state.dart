import 'package:equatable/equatable.dart';

abstract class FinishOrderState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FinishOrderInitial extends FinishOrderState {}

class FinishOrderLoading extends FinishOrderState {}

class FinishOrderSuccess extends FinishOrderState {
  final Map<String, dynamic> response;

  FinishOrderSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class FinishOrderFailure extends FinishOrderState {
  final String error;

  FinishOrderFailure(this.error);

  @override
  List<Object?> get props => [error];
}
