import 'package:equatable/equatable.dart';

abstract class AcceptOrRejectProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AcceptOrRejectProductInitial extends AcceptOrRejectProductState {}

class AcceptProductLoading extends AcceptOrRejectProductState {}

class AcceptProductSuccess extends AcceptOrRejectProductState {
  final Map<String, dynamic> response;

  AcceptProductSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class AcceptProductFailure extends AcceptOrRejectProductState {
  final String error;

  AcceptProductFailure(this.error);

  @override
  List<Object?> get props => [error];
}


class RejectProductLoading extends AcceptOrRejectProductState {}

class RejectProductSuccess extends AcceptOrRejectProductState {
  final Map<String, dynamic> response;

  RejectProductSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class RejectProductFailure extends AcceptOrRejectProductState {
  final String error;

  RejectProductFailure(this.error);

  @override
  List<Object?> get props => [error];
}




