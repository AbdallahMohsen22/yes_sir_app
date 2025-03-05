import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/rate_cubit/rate_state.dart';
import '../../shared/shared/Network/end_points.dart';

class RateCubit extends Cubit<RateState> {
  final Dio dio;

  RateCubit(this.dio) : super(RateWorkerInitial());

  ///   العميل هيقيم العامل
  Future<void> rateWorker({
    required int workerId,
    required int rate,
    String? description,

  }) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(RateWorkerFailure("Authentication token is missing"));
      return;
    }

    emit(RateWorkerLoading());

    String url = '$BASE_URL$rate_worker';  //   العميل هيقيم العامل

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    try {
      final response = await dio.post(
        url,
        options: Options(headers: headers),
        data: {
          "worker_id": workerId,
          "rate": rate,
          "description": description,
        },
      );

      if (response.statusCode == 200) {
        log("Response: ${response.data}");
        emit(RateWorkerSuccess(response.data));
      } else {
        emit(RateWorkerFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(RateWorkerFailure("Server error: Please try again later"));
      } else {
        emit(RateWorkerFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(RateWorkerFailure(e.toString()));
    }
  }


  /// العامل هو اللي هيقيم العميل
  Future<void> rateClient({
    required int clientId,
    required int rate,
    String? description,

  }) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(RateClientFailure("Authentication token is missing"));
      return;
    }

    emit(RateClientLoading());

    String url = '$BASE_URL$rate_client';  //   العميل هيقيم العامل

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    try {
      final response = await dio.post(
        url,
        options: Options(headers: headers),
        data: {
          "client_id": clientId,
          "rate": rate,
          "description": description,
        },
      );

      if (response.statusCode == 200) {
        log("Response: ${response.data}");
        emit(RateClientSuccess(response.data));
      } else {
        emit(RateClientFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e,stackTrace) {
      log("DioException: ${e.toString()}");
      log("DioException: ${stackTrace.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(RateClientFailure("Server error: Please try again later"));
      } else {
        emit(RateClientFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(RateClientFailure(e.toString()));
    }
  }

}