import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/shared/Network/end_points.dart';
import 'cancel_order_state.dart';

class CancelOrderCubit extends Cubit<CancelOrderState> {
  final Dio dio;

  CancelOrderCubit(this.dio) : super(CancelOrderInitial());

  Future<void> cancelOrder(int orderId) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(CancelOrderFailure("Authentication token is missing"));
      return;
    }

    emit(CancelOrderLoading());

    String url = '$BASE_URL$cancel_order$orderId';

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    try {
      final response = await dio.post(
        url,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        log("Cancel Oreder success==>>${response.data}");
        emit(CancelOrderSuccess(response.data));
      } else {
        emit(CancelOrderFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(CancelOrderFailure("Server error: Please try again later"));
      } else {
        emit(CancelOrderFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(CancelOrderFailure(e.toString()));
    }
  }
}