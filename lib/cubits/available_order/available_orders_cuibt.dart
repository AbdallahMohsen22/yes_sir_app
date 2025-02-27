import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:yes_sir/models/available_orders_model.dart';
import 'package:yes_sir/services/available_orders_service.dart';

part 'available_orders_state.dart';

class AvailableOrdersCubit extends Cubit<AvailableOrdersState> {
  AvailableOrdersCubit() : super(AvailableOrdersInitial());

  Future<void> getAvailableOrders() async {
    try {
      emit(AvailableOrdersLoading());
      final availableOrders = await fetchAvailableOrders();
      emit(AvailableOrdersSuccess(availableOrders));
    } catch (e) {
      emit(AvailableOrdersFailure(e.toString()));
    }
  }
}