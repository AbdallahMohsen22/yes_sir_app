import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:yes_sir/models/trade_model.dart';
import 'package:yes_sir/shared/shared/Network/end_points.dart';

Future<List<Trade>> fetchTrades() async {
  final response = await http.get(Uri.parse(
      '$BASE_URL$ALLTrades'
  ));

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    final List<dynamic> tradesJson = jsonResponse['data'];
    return tradesJson.map((json) => Trade.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load trades');
  }
}