import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/one_product_model.dart';
import '../shared/shared/Network/end_points.dart';

Future<ProductModel> fetchOneProduct(String productID) async {
  String langCode = "en";
  await SharedPreferences.getInstance().then((value) {
    langCode = value.getString("langCode") ?? "en";
  });
  final url = Uri.parse("$BASE_URL/one-product/$productID");

  final response = await http.get(
    url,
    headers: {"Accept": "application/json", "lang": langCode},
  );

  if (response.statusCode == 200) {
    final responseBody = jsonDecode(response.body);
    return ProductModel.fromJson(responseBody);
  } else {
    throw Exception("Failed to load product");
  }
}
