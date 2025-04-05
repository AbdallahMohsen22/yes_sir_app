import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:yes_sir/shared/shared/Network/end_points.dart';
import 'city_model.dart';



class CityService {
  final Dio _dio = Dio();

  Future<List<CityData>> fetchCities(int id) async {
    try {
      final response = await _dio.get(
        '$BASE_URL$ALLCities/$id',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'lang': 'ar'
          },
        ),
      );
      if (response.data['status'] == true) {
        //log("Api Cities Success===>>>>${response.data}");
        final List<dynamic> citiesJson = response.data['data'];
        return citiesJson.map((json) => CityData.fromJson(json)).toList();
      } else {
        throw Exception("Failed to load cities");
      }
    } catch (e) {
      log('Error fetching cities: $e');
      return [];
    }
  }
}
