import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/models/available_orders_model.dart';
import 'dart:convert';
import '../shared/shared/Network/end_points.dart';

Future<AvailableOrdersModel> fetchAvailableOrders() async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$available_order");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("Available orders==>>$jsonResponse");
    return AvailableOrdersModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load orders");
  }
}