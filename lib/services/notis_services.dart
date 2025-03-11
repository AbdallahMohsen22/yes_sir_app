import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notis_model.dart';
import '../shared/shared/Network/end_points.dart';

///client
Future<NotisCountModel> fetchNotisCount() async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL/clients/notifications_count");
  final response = await http.get(url, headers: {
    "Content-Type": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    return NotisCountModel.fromJson(jsonResponse);
  } else {
    throw Exception(response.body);
  }
}

Future<NotisModel> fetchAllNotis() async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL/clients/notifications");
  final response = await http.get(url, headers: {
    "Content-Type": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("Notifications ==>>${jsonResponse}");
    return NotisModel.fromJson(jsonResponse);
  } else {
    throw Exception(response.body);
  }
}


///////////////////////////////////////////////////
///Worker
Future<NotisCountModel> fetchNotisCountWorker() async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL/workers/notifications_count");
  final response = await http.get(url, headers: {
    "Content-Type": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    return NotisCountModel.fromJson(jsonResponse);
  } else {
    throw Exception(response.body);
  }
}

Future<NotisModel> fetchAllNotisWorker() async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL/workers/notifications");
  final response = await http.get(url, headers: {
    "Content-Type": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("Notifications Worker==>>${jsonResponse}");
    return NotisModel.fromJson(jsonResponse);
  } else {
    throw Exception(response.body);
  }
}
