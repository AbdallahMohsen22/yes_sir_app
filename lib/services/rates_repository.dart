// repositories/rates_repository.dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/models/rates_model.dart';
import 'package:yes_sir/shared/shared/Network/end_points.dart';

class RatesRepository {
  final Dio dio;

  RatesRepository({required this.dio});

  ///Worker
  Future<RatesResponse> fetchRatesWorker({String? url, int? page}) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    try {
      final response = await dio.get(
        url ?? '$BASE_URL$get_rates_workers',
        queryParameters: page != null ? {'page': page} : null,
        options: Options(
          headers: {
            "Accept": "application/json",
            'Authorization': 'Bearer $token'
          },
        ),
      );
      print('RAW RESPONSE: ${response.data}'); // Add this line
      print('Type of id: ${response.data['data']['prev_page_url'].runtimeType}'); // Check type

      return RatesResponse.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception('Failed to load rates: ${e.message}');
    }
  }


  ///Client
  Future<RatesResponse> fetchRatesClient({String? url, int? page}) async {
    String? token;
    await SharedPreferences.getInstance().then((value) {
      token = value.getString("token");
    });
    try {
      final response = await dio.get(
        url ?? '$BASE_URL$get_rates_clients',
        queryParameters: page != null ? {'page': page} : null,
        options: Options(
          headers: {
            "Accept": "application/json",
            'Authorization': 'Bearer $token'
          },
        ),
      );
      print('RAW RESPONSE: ${response.data}'); // Add this line
      print('Type of id: ${response.data['data']['prev_page_url'].runtimeType}'); // Check type

      return RatesResponse.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception('Failed to load rates: ${e.message}');
    }
  }
}