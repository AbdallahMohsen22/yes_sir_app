import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/notis_model.dart';
import '../../services/notis_services.dart';
part 'notis_state_worker.dart';

class NotisCubitWorker extends Cubit<NotisStateWorkers> {
  NotisCubitWorker() : super(NotisInitialWorkers());
  NotisCountModel? _lastNotisCount; // الاحتفاظ بالبيانات السابقة

  ///Worker
  Future<void> getNotisCountWorker() async {
    try {
      final notisCount = await fetchNotisCountWorker();

      if (_lastNotisCount != notisCount) {
        _lastNotisCount = notisCount;
        emit(GetNotisCountSuccessWorkers(notisCount: notisCount));
      }
    } catch (e) {
      emit(GetNotisCountFaluireWorkers(e.toString()));
    }
  }

  Future<void> getAllNotisWorker() async {
    emit(GetNotisLoadingWorkers());
    log("Emitted: GetNotisLoadingWorkers");
    try {
      final allNotis = await fetchAllNotisWorker();
      emit(GetNotisSuccessWorkers(allnotis: allNotis));
      log("Emitted: GetNotisSuccessWorkers");
    } catch (e) {
      emit(GetNotisFaluireWorkers(e.toString()));
      log("Emitted: GetNotisFaluireWorkers");
    }
  }
}
