import 'package:equatable/equatable.dart';

abstract class PayOnlineState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PayOnlineInitial extends PayOnlineState {}

class PayOnlineLoading extends PayOnlineState {}

class PayOnlineSuccess extends PayOnlineState {
  final Map<String, dynamic> response;

  PayOnlineSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class PayOnlineFailure extends PayOnlineState {
  final String error;

  PayOnlineFailure(this.error);

  @override
  List<Object?> get props => [error];
}
