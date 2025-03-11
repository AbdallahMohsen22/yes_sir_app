part of 'notis_cubit.dart';

class NotisState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class NotisInitial extends NotisState {}

final class GetNotisCountSuccess extends NotisState {
  final NotisCountModel notisCount;
  GetNotisCountSuccess({required this.notisCount});

  @override
  List<Object?> get props => [notisCount];
}

final class GetNotisCountFaluire extends NotisState {
  final String errMessage;
  GetNotisCountFaluire(this.errMessage);

  @override
  List<Object?> get props => [errMessage];
}

final class GetNotisLoading extends NotisState {}

final class GetNotisSuccess extends NotisState {
  final NotisModel allnotis;
  GetNotisSuccess({required this.allnotis});

  @override
  List<Object?> get props => [allnotis];
}

final class GetNotisFaluire extends NotisState {
  final String errMessage;
  GetNotisFaluire(this.errMessage);

  @override
  List<Object?> get props => [errMessage];
}



