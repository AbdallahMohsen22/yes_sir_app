import 'package:equatable/equatable.dart';

abstract class ApproveOrderWorkerState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ApproveOrderWorkerInitial extends ApproveOrderWorkerState {}

class ApproveOrderWorkerLoading extends ApproveOrderWorkerState {}

class ApproveOrderWorkerSuccess extends ApproveOrderWorkerState {
  final Map<String, dynamic> response;

  ApproveOrderWorkerSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class ApproveOrderWorkerFailure extends ApproveOrderWorkerState {
  final String error;

  ApproveOrderWorkerFailure(this.error);

  @override
  List<Object?> get props => [error];
}


class StartOrderWorkerLoading extends ApproveOrderWorkerState {}

class StartOrderWorkerSuccess extends ApproveOrderWorkerState {
  final Map<String, dynamic> response;

  StartOrderWorkerSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class StartOrderWorkerFailure extends ApproveOrderWorkerState {
  final String error;

  StartOrderWorkerFailure(this.error);

  @override
  List<Object?> get props => [error];
}


class EndOrderWorkerLoading extends ApproveOrderWorkerState {}

class EndOrderWorkerSuccess extends ApproveOrderWorkerState {
  final Map<String, dynamic> response;

  EndOrderWorkerSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class EndOrderWorkerFailure extends ApproveOrderWorkerState {
  final String error;

  EndOrderWorkerFailure(this.error);

  @override
  List<Object?> get props => [error];
}
