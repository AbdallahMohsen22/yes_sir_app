import 'package:equatable/equatable.dart';

abstract class RequestProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RequestProductInitial extends RequestProductState {}

class RequestProductLoading extends RequestProductState {}

class RequestProductSuccess extends RequestProductState {
  final Map<String, dynamic> response;

  RequestProductSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class RequestProductFailure extends RequestProductState {
  final String error;

  RequestProductFailure(this.error);

  @override
  List<Object?> get props => [error];
}
