import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/shared/Network/end_points.dart';
import 'contact_us_state.dart';

class ContactUsCubit extends Cubit<ContactUsState> {
  final Dio dio;

  ContactUsCubit(this.dio) : super(ContactUsInitial());

  Future<void> contactUsClient({
    required int clientId,
    required String name,
    required String email,
    required String phone,
    required String title,
    required String body,
  }) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(ContactUsFailure("Authentication token is missing"));
      return;
    }

    emit(ContactUsLoading());

    const String url = '$BASE_URL$contact_us';

    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    // Create a FormData object for multipart/form-data
    final formData = FormData.fromMap({
      "client_id": clientId,
      "name": name,
      "email": email,
      "phone": phone,
      "title": title,
      "body": body,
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
        emit(ContactUsSuccess(response.data));
      } else {
        emit(ContactUsFailure(response.statusMessage ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 422) {
        // Handle 422 Unprocessable Entity Error
        final errorResponse = e.response?.data;
        log("422 Error Response: $errorResponse");
        emit(ContactUsFailure("$errorResponse"));
      } else if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(ContactUsFailure("Server error: Please try again later"));
      } else {
        emit(ContactUsFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(ContactUsFailure(e.toString()));
    }
  }

  Future<void> contactUsWorker({
    required int workerId,
    required String name,
    required String email,
    required String phone,
    required String title,
    required String body,
  }) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(ContactUsFailure("Authentication token is missing"));
      return;
    }

    emit(ContactUsLoading());

    const String url = '$BASE_URL$contact_us';

    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', // Ensure the token is prefixed with 'Bearer'
    };

    // Create a FormData object for multipart/form-data
    final formData = FormData.fromMap({
      "worker_id": workerId,
      "name": name,
      "email": email,
      "phone": phone,
      "title": title,
      "body": body,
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
        emit(ContactUsSuccess(response.data));
      } else {
        emit(ContactUsFailure(response.statusMessage ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.response?.data}");
      if (e.response?.statusCode == 422) {
        // Handle 422 Unprocessable Entity Error
        final errorResponse = e.response?.data;
        log("422 Error Response: $errorResponse");
        emit(ContactUsFailure("$errorResponse"));
      } else if (e.response?.statusCode == 500) {
        // Handle 500 Internal Server Error
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(ContactUsFailure("Server error: Please try again later"));
      } else {
        emit(ContactUsFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(ContactUsFailure(e.toString()));
    }
  }
}