import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/cubits/pay_online_cubit/pay_online_state.dart';
import '../../layout/payment/payment_web_view.dart';
import '../../shared/shared/Network/end_points.dart';
import 'package:flutter/material.dart';

class PayOnlineCubit extends Cubit<PayOnlineState> {
  final Dio dio;

  PayOnlineCubit(this.dio) : super(PayOnlineInitial());

  Future<void> payOnline(int orderId, BuildContext context) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    log("token===>>$token");
    if (token == null) {
      emit(PayOnlineFailure("Authentication token is missing"));
      return;
    }

    emit(PayOnlineLoading());

    String url = '$BASE_URL$pay_online$orderId';

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };

    try {
      final response = await dio.post(
        url,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        log("Payment is success ==>> ${response.data}");
        final paymentLink = response.data['data']['payment_link'];

        // Navigate to the WebView screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PaymentWebViewScreen(paymentLink: paymentLink),
          ),
        );

        emit(PayOnlineSuccess(response.data));
      } else {
        emit(PayOnlineFailure(response.data ?? "Unknown error"));
      }
    } on DioException catch (e) {
      log("DioException: ${e.toString()}");
      if (e.response?.statusCode == 500) {
        final errorResponse = e.response?.data;
        log("500 Error Response: $errorResponse");
        emit(PayOnlineFailure("Server error: Please try again later"));
      } else {
        emit(PayOnlineFailure(e.toString()));
      }
    } catch (e, stackTrace) {
      log(e.toString());
      log(stackTrace.toString());
      emit(PayOnlineFailure(e.toString()));
    }
  }
}