import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/models/one_available_order.dart';
import 'dart:convert';
import '../models/all_orders_model.dart';
import '../models/one_order_model.dart';
import '../shared/shared/Network/end_points.dart';

///Client
Future<AllOrdersModel> fetchAllOrders() async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$Myorders");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    //log("All orders==>>${jsonResponse}");
    return AllOrdersModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load orders");
  }
}

Future<OneOrderModel> fetchOrder(int orderID) async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$OneOrders$orderID");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("One order ===>>$jsonResponse");
    return OneOrderModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load order");
  }
}

///Workers
Future<OneAvailableOrderModel> fetchAvailableOrder(int orderID) async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$oneAvailableOrders$orderID");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("Available order ==>> ${jsonResponse}");
    return OneAvailableOrderModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load order===>>${response.body}");
  }
}

Future<AllOrdersModel> fetchAcceptedOrdersWorker() async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$accepted_worker_orders");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    //log("All orders==>>${jsonResponse}");
    return AllOrdersModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load orders");
  }
}

Future<OneOrderModel> fetchAcceptedOrder(int orderID) async {
  String? token;
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$accepted_worker_one_order$orderID");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });
  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("Accepted order ==>>${jsonResponse}");
    return OneOrderModel.fromJson(jsonResponse);
  } else {
    log("Accepted order ==>>${response.body}");
    throw Exception("Failed to load order");
  }
}
