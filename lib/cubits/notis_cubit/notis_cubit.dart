import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/notis_model.dart';
import '../../services/notis_services.dart';
part 'notis_state.dart';

class NotisCubit extends Cubit<NotisState> {
  NotisCubit() : super(NotisInitial());
  NotisCountModel? _lastNotisCount; // الاحتفاظ بالبيانات السابقة

  ///client
  Future<void> getNotisCountClient() async {
    try {
      final notisCount = await fetchNotisCount();

      if (_lastNotisCount != notisCount) {
        _lastNotisCount = notisCount;
        emit(GetNotisCountSuccess(notisCount: notisCount));
      }
    } catch (e) {
      emit(GetNotisCountFaluire(e.toString()));
    }
  }

  Future<void> getAllNotisClient() async {
    emit(GetNotisLoading()); // Emit loading state
    try {
      final allNotis = await fetchAllNotis();
      emit(GetNotisSuccess(allnotis: allNotis));
    } catch (e) {
      emit(GetNotisFaluire(e.toString()));
    }
  }
}
