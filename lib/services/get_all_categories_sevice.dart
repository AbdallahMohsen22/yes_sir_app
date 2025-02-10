import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/all_categories_model.dart';
import '../shared/shared/Network/end_points.dart';

Future<AllCategories> fetchCategories() async {
  String langCode = "en";
  await SharedPreferences.getInstance().then((value) {
    langCode = value.getString("langCode") ?? "en";
  });

  final url = Uri.parse("$BASE_URL$ALLTrades");
  final response = await http
      .get(url, headers: {"Accept": "application/json", "lang": langCode});

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("All Trade==>>${jsonResponse}");
    return AllCategories.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load categories");
  }
}
