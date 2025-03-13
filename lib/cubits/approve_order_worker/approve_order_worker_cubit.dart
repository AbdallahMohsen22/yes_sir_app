import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/shared/Network/end_points.dart';
import 'approve_order_worker_state.dart';

class ApproveOrderWorkerCubit extends Cubit<ApproveOrderWorkerState> {
  final Dio dio;

  ApproveOrderWorkerCubit(this.dio) : super(ApproveOrderWorkerInitial());

  ///approve (pending ->> accepted_by_worker)
  Future<void> approveOrderWorker(int orderId) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(ApproveOrderWorkerFailure("Authentication token is missing"));
      return;
    }

    emit(ApproveOrderWorkerLoading());

    String url = '$BASE_URL/workers/orders/$orderId/$approve_worker';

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
        log("Approve order===>>${response.data}");
        final responseData = response.data;

        // Check if the status is false
        if (responseData['status'] == false) {
          // Extract the error message from the response
          final errorMessage = responseData['msg'] ?? "Unknown error";
          emit(ApproveOrderWorkerFailure(errorMessage)); // Emit the error message
        } else {
          // If status is true, emit success
          emit(ApproveOrderWorkerSuccess(responseData));
        }
      } else {
        // Handle other status codes
        emit(ApproveOrderWorkerFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(ApproveOrderWorkerFailure("Server error: Please try again later"));
      } else {
        emit(ApproveOrderWorkerFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(ApproveOrderWorkerFailure(e.toString()));
    }
  }

  /// start  (accepted_by_worker ->> start)
  Future<void> startOrderWorker(int orderId) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(StartOrderWorkerFailure("Authentication token is missing"));
      return;
    }

    emit(StartOrderWorkerLoading());

    String url = '$BASE_URL/workers/orders/$orderId/$start_worker';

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
        log("Approve order===>>${response.data}");
        final responseData = response.data;

        // Check if the status is false
        if (responseData['status'] == false) {
          // Extract the error message from the response
          final errorMessage = responseData['msg'] ?? "Unknown error";
          emit(StartOrderWorkerFailure(errorMessage)); // Emit the error message
        } else {
          // If status is true, emit success
          emit(StartOrderWorkerSuccess(responseData));
        }
      } else {
        // Handle other status codes
        emit(StartOrderWorkerFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(StartOrderWorkerFailure("Server error: Please try again later"));
      } else {
        emit(StartOrderWorkerFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(StartOrderWorkerFailure(e.toString()));
    }
  }

  /// end  (start ->> end)
  Future<void> endOrderWorker(
      int orderId,
      File? photo,
      String? price,
      String? workerNote,
      ) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(EndOrderWorkerFailure("Authentication token is missing"));
      return;
    }

    emit(EndOrderWorkerLoading());

    String url = '$BASE_URL/workers/orders/$orderId/$end_worker';

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    final formData = FormData.fromMap({
      "price": price,
      "worker_note": workerNote,
      if (photo != null)
        "photo": await MultipartFile.fromFile(
          photo.path,
          filename: photo.path.split('/').last, // Use the file name
        ),
    });

    try {
      final response = await dio.post(
        url,
        options: Options(headers: headers),
        data: formData,
      );

      if (response.statusCode == 200) {
        log("Approve order===>>${response.data}");
        final responseData = response.data;

        // Check if the status is false
        if (responseData['status'] == false) {
          // Extract the error message from the response
          final errorMessage = responseData['msg'] ?? "Unknown error";
          emit(EndOrderWorkerFailure(errorMessage)); // Emit the error message
        } else {
          // If status is true, emit success
          emit(EndOrderWorkerSuccess(responseData));
        }
      } else {
        // Handle other status codes
        emit(EndOrderWorkerFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(EndOrderWorkerFailure("Server error: Please try again later"));
      } else {
        emit(EndOrderWorkerFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(EndOrderWorkerFailure(e.toString()));
    }
  }
}