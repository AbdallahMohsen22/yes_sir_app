part of 'notis_cubit_worker.dart';

class NotisStateWorkers extends Equatable {
  @override
  List<Object?> get props => [];
}

final class NotisInitialWorkers extends NotisStateWorkers {}

final class GetNotisCountSuccessWorkers extends NotisStateWorkers {
  final NotisCountModel notisCount;
  GetNotisCountSuccessWorkers({required this.notisCount});

  @override
  List<Object?> get props => [notisCount];
}

final class GetNotisCountFaluireWorkers extends NotisStateWorkers {
  final String errMessage;
  GetNotisCountFaluireWorkers(this.errMessage);

  @override
  List<Object?> get props => [errMessage];
}

final class GetNotisLoadingWorkers extends NotisStateWorkers {}

final class GetNotisSuccessWorkers extends NotisStateWorkers {
  final NotisModel allnotis;
  GetNotisSuccessWorkers({required this.allnotis});

  @override
  List<Object?> get props => [allnotis];
}

final class GetNotisFaluireWorkers extends NotisStateWorkers {
  final String errMessage;
  GetNotisFaluireWorkers(this.errMessage);

  @override
  List<Object?> get props => [errMessage];
}


