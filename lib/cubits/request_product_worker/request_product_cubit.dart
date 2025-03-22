import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/request_product_worker/request_product_state.dart';
import '../../shared/shared/Network/end_points.dart';

class RequestProductCubit extends Cubit<RequestProductState> {
  final Dio dio;

  RequestProductCubit(this.dio) : super(RequestProductInitial());

  Future<void> requestProductWorker({
    required int orderId,
    //required int amount,
    required double price,
    required String name,
  }) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(RequestProductFailure("Authentication token is missing"));
      return;
    }

    emit(RequestProductLoading());

    String url = '$BASE_URL$request_product$orderId';

    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    // Create a FormData object for multipart/form-data
    final formData = FormData.fromMap({
      "name": name,
      "price": price,
      //"amount": amount,
    });

    // Log the request payload for debugging
    log("Request Payload: $formData");

    try {
      final response = await dio.post(
        url,
        options: Options(headers: headers),
        data: formData,
      );

      if (response.statusCode == 200) {
        log("Request product ==>> ${response.data}");
        emit(RequestProductSuccess(response.data));
      } else {
        emit(RequestProductFailure(response.statusMessage ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 422) {
        // Handle 422 Unprocessable Entity Error
        final errorResponse = e.response?.data;
        log("422 Error Response: $errorResponse");
        emit(RequestProductFailure("$errorResponse"));
      } else if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(RequestProductFailure("Server error: Please try again later"));
      } else {
        emit(RequestProductFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(RequestProductFailure(e.toString()));
    }
  }
}