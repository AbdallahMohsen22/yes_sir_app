import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/one_service_model.dart';
import '../shared/shared/Network/end_points.dart';

Future<ServiceModel> fetchOneProduct(String serviceID,String cityId) async {
  String langCode = "en";
  await SharedPreferences.getInstance().then((value) {
    langCode = value.getString("langCode") ?? "en";
  });
  final url = Uri.parse("$BASE_URL$get_one_service?service_id=$serviceID&city_id=$cityId");

  final response = await http.get(
    url,
    headers: {"Accept": "application/json", "lang": langCode},
  );

  if (response.statusCode == 200) {
    final responseBody = jsonDecode(response.body);
    return ServiceModel.fromJson(responseBody);
  } else {
    throw Exception("Failed to load product");
  }
}
