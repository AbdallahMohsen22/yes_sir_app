import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/shared/Network/end_points.dart';
import 'finish_order_state.dart';

class FinishOrderCubit extends Cubit<FinishOrderState> {
  final Dio dio;

  FinishOrderCubit(this.dio) : super(FinishOrderInitial());

  /// finished (end ->> finished)
  Future<void> finishOrder(int orderId) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(FinishOrderFailure("Authentication token is missing"));
      return;
    }

    emit(FinishOrderLoading());

    String url = '$BASE_URL$finish_order$orderId';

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
        emit(FinishOrderSuccess(response.data));
      } else {
        emit(FinishOrderFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(FinishOrderFailure("Server error: Please try again later"));
      } else {
        emit(FinishOrderFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(FinishOrderFailure(e.toString()));
    }
  }
}