import 'package:equatable/equatable.dart';

abstract class ContactUsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ContactUsInitial extends ContactUsState {}

class ContactUsLoading extends ContactUsState {}

class ContactUsSuccess extends ContactUsState {
  final Map<String, dynamic> response;

  ContactUsSuccess(this.response);

  @override
  List<Object?> get props => [response];
}

class ContactUsFailure extends ContactUsState {
  final String error;

  ContactUsFailure(this.error);

  @override
  List<Object?> get props => [error];
}
