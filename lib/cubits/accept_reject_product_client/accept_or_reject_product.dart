import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/shared/Network/end_points.dart';
import 'accept_or_reject_product_state.dart';

class AcceptOrRejectProductCubit extends Cubit<AcceptOrRejectProductState> {
  final Dio dio;

  AcceptOrRejectProductCubit(this.dio) : super(AcceptOrRejectProductInitial());

  /// accept Product
  Future<void> acceptProduct(int productId) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(AcceptProductFailure("Authentication token is missing"));
      return;
    }

    emit(AcceptProductLoading());

    String url = '$BASE_URL$accept_product$productId';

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
        emit(AcceptProductSuccess(response.data));
      } else {
        emit(AcceptProductFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(AcceptProductFailure("Server error: Please try again later"));
      } else {
        emit(AcceptProductFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(AcceptProductFailure(e.toString()));
    }
  }


  /// reject Product
  Future<void> rejectProduct(int productId) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(RejectProductFailure("Authentication token is missing"));
      return;
    }

    emit(RejectProductLoading());

    String url = '$BASE_URL$accept_product$productId';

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
        emit(RejectProductSuccess(response.data));
      } else {
        emit(RejectProductFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(RejectProductFailure("Server error: Please try again later"));
      } else {
        emit(RejectProductFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(RejectProductFailure(e.toString()));
    }
  }
}