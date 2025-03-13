import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:yes_sir/models/about_us_model.dart';
import 'dart:convert';
import '../shared/shared/Network/end_points.dart';

Future<AboutUsModel> aboutUsService() async {

  final url = Uri.parse("$BASE_URL$about_us");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
      });

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("About Us==>>${jsonResponse}");
    return AboutUsModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load About Us");
  }
}
