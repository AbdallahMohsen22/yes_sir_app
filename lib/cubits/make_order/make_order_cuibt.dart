import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/shared/Network/end_points.dart';
import 'make_order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final Dio dio;

  OrderCubit(this.dio) : super(OrderInitial());

  Future<void> makeOrder({
    required int tradeId,
    required int clientId,
    required String note,
    required List<Map<String, dynamic>> services,
  }) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    emit(OrderLoading());

    const String url = '$BASE_URL$CreateOrder';

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': '$token', // Replace with actual token
    };

    final data = {
      "trade_id": tradeId,
      "client_id": clientId,
      "note": note,
      "services": services,
    };

    try {
      final response = await dio.post(
        url,
        options: Options(headers: headers),
        data: data,
      );

      if (response.statusCode == 200) {
        emit(OrderSuccess(response.data));
      } else {
        emit(OrderFailure(response.statusMessage ?? "Unknown error"));
      }
    } catch (e,stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(OrderFailure(e.toString()));
    }
  }
}
