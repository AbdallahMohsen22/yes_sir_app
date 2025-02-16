import 'package:http/http.dart' as http;
import 'dart:convert';
import '../shared/shared/Network/end_points.dart';

///Clients
Future<void> resetPasswordServiceClients(String email) async {
  final url = Uri.parse("$BASE_URL$RESET_Password_clients");
  final response = await http.post(url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({'email': email}));
  if (response.statusCode == 200) {
  } else {
    throw Exception('Failed to reset password');
  }
}

Future<Map<String, dynamic>> checkCodeServiceClients(CheckCode checkCode) async {
  final url = Uri.parse("$BASE_URL$reset_with_code_client");

  final response = await http.post(
    url,
    headers: {
      "Accept": "application/json",
      "Content-Type": "application/json",
    },
    body: jsonEncode({
      'code': checkCode.code.trim(),
      'email': checkCode.email.trim(),
      'password': checkCode.password,
      'password_confirmation': checkCode.password_confirmation
    }),
  );

  return jsonDecode(response.body);
}


///Workers
Future<void> resetPasswordServiceWorkers(String email) async {
  final url = Uri.parse("$BASE_URL$RESET_Password_workers");
  final response = await http.post(url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({'email': email}));
  if (response.statusCode == 200) {
  } else {
    throw Exception('Failed to reset password');
  }
}

Future<Map<String, dynamic>> checkCodeServiceWorkers(CheckCode checkCode) async {
  final url = Uri.parse("$BASE_URL$reset_with_code_workers");

  final response = await http.post(
    url,
    headers: {
      "Accept": "application/json",
      "Content-Type": "application/json",
    },
    body: jsonEncode({
      'code': checkCode.code.trim(),
      'email': checkCode.email.trim(),
      'password': checkCode.password,
      'password_confirmation': checkCode.password_confirmation
    }),
  );

  return jsonDecode(response.body);
}

class CheckCode {
  final String code, email, password, password_confirmation;

  CheckCode(
      {required this.code,
      required this.email,
      required this.password,
      required this.password_confirmation});
}
