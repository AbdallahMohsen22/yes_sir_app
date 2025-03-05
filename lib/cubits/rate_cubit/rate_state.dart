import 'package:equatable/equatable.dart';

abstract class RateState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RateWorkerInitial extends RateState {}

class RateWorkerLoading extends RateState {}

class RateWorkerSuccess extends RateState {
  final Map<String, dynamic> response;

  RateWorkerSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class RateWorkerFailure extends RateState {
  final String error;

  RateWorkerFailure(this.error);

  @override
  List<Object?> get props => [error];
}



class RateClientInitial extends RateState {}

class RateClientLoading extends RateState {}

class RateClientSuccess extends RateState {
  final Map<String, dynamic> response;

  RateClientSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class RateClientFailure extends RateState {
  final String error;

  RateClientFailure(this.error);

  @override
  List<Object?> get props => [error];
}