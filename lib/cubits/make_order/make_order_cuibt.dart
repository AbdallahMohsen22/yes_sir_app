import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import '../../shared/shared/Network/end_points.dart';
import 'make_order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final Dio dio;

  OrderCubit(this.dio) : super(OrderInitial());

  Future<void> makeOrder({
    required int tradeId,
    required String note,
    required String visitDate,
    required String visitTime,
    required String realAddress,
    required String lng,
    required String lat,
    int? cityId,
    int? canAddProduct,
    int? addToReport,
    File? photo,
    required List<Map<String, dynamic>> services, // Accept List<Map<String, dynamic>>
  }) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(OrderFailure("Authentication token is missing"));
      return;
    }

    emit(OrderLoading());

    const String url = '$BASE_URL$CreateOrder';

    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    // Create a FormData object for multipart/form-data
    final formData = FormData.fromMap({
      "trade_id": tradeId,
      "note": note,
      "visit_date": visitDate,
      "visit_time": visitTime,
      "services": services, // Encode the services list as JSON
      "real_address": realAddress,
      "lat": lat,
      "lng": lng,
      "can_add_product": canAddProduct, // 0 or 1
      "add_to_report": addToReport,
      "city_id": cityId,
      // Add the photo file if it exists
      if (photo != null)
        "photo": await MultipartFile.fromFile(
          photo.path,
          filename: photo.path.split('/').last, // Use the file name
        ),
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
        emit(OrderSuccess(response.data));
      } else {
        emit(OrderFailure(response.statusMessage ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 422) {
        // Handle 422 Unprocessable Entity Error
        final errorResponse = e.response?.data;
        log("422 Error Response: $errorResponse");
        emit(OrderFailure("$errorResponse"));
      } else if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(OrderFailure("Server error: Please try again later"));
      } else {
        emit(OrderFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(OrderFailure(e.toString()));
    }
  }
}