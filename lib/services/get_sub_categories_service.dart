import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/sub_categories.dart';
import '../shared/shared/Network/end_points.dart';

Future<SubCategoriesModel> fecthSubCategories(int subNumber, int? cityID) async {
  String langCode = "en";
  await SharedPreferences.getInstance().then((value) {
    langCode = value.getString("langCode") ?? "en";
  });
  final url = Uri.parse('$BASE_URL$ONETradeWithID$subNumber?city_id=$cityID');

  final response = await http.get(url, headers: {
    "Accept": "application/json",
    "lang": langCode,
  });

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    print(jsonResponse.toString());
    return SubCategoriesModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load categories");
  }
}
