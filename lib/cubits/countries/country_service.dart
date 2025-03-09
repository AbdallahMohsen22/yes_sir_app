import 'package:dio/dio.dart';
import 'package:yes_sir/shared/shared/Network/end_points.dart';

import 'country_model.dart';


class CountryService {
  final Dio _dio = Dio();

  Future<List<CountryData>> fetchCountries() async {
    try {
      final response = await _dio.get(
          '$BASE_URL$ALLCountries',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'lang': 'ar'
          },
        ),
      );
      if (response.data['status'] == true) {
        //print("Api Countries Success===>>>>${response.data}");
        final List<dynamic> countriesJson = response.data['data'];
        return countriesJson.map((json) => CountryData.fromJson(json)).toList();
      } else {
        throw Exception("Failed to load countries");
      }
    } catch (e) {
      print('Error fetching countries: $e');
      return [];
    }
  }
}
