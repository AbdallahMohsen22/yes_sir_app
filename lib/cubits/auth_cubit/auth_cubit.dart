import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/models/company_model.dart';
import 'package:yes_sir/models/user_model.dart';
import '../../shared/shared/Network/end_points.dart';
import '../../shared/shared/constants.dart';
part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());
  bool isSignInDone = false;
  String? _token;
  String? name;
  String? email;
  String? phone;
  String? id_number;
  String? _currency;
  String? company_name;
  String? isCompany;
  double? long;
  double? lat;
  int? cityId;
  int? countryId;

  Future<void> registerUser(UserModel user) async {
    emit(AuthLoading());

    final url = Uri.parse("$BASE_URL$REGISTER");
    final response = await http.post(
      url,
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 201) {
      final responseBody = jsonDecode(response.body);

      if (responseBody['message'] == "Client registered successfully") {

          emit(RegAuthSuccess('Client registered successfully'));
          log("User registered successfully");

      } else {
        // Handle unexpected success response
        emit(AuthFailure("Unexpected response: ${responseBody['message']}"));
        log("Unexpected response: ${responseBody['message']}");

      }
    } else if (response.statusCode == 422) {
      // Failure case (validation errors)
      final responseBody = jsonDecode(response.body);

      if (responseBody['errors'] != null) {
        String errorMessage = 'The email or phone has already been taken';

        // Check for email error
        if (responseBody['errors']['email'] != null) {
          errorMessage = 'The email has already been taken.';
          log("The email has already been taken.");
        }

        // Check for phone error
        if (responseBody['errors']['phone'] != null) {
          if (errorMessage.isNotEmpty) {
            errorMessage += '\n'; // Add a newline if both errors are present
          }
          errorMessage += 'The phone number has already been taken.';
          log("The phone number has already been taken.");
        }

        // Emit failure state with the error message
        emit(AuthFailure(responseBody['message']));
        log("Failed to register user. Please try again.");
      } else {
        // Handle unexpected error response
        emit(AuthFailure("Failed to register user. Please try again."));
        log("Failed to register user. Unexpected error: ${response.body}");
      }
    } else {
      // Handle other failure cases
      emit(AuthFailure(
          "Failed to register user. Status code: ${response.statusCode}"));
      log("Failed to register user. Status code: ${response.statusCode}");
      log("Response body: ${response.body}");
    }
  }

  Future<void> registerCompanyUser(CompanyModel company) async {
    emit(AuthLoading());

    final url = Uri.parse("$BASE_URL$REGISTER_Company_client");
    var request = http.MultipartRequest('POST', url);

    // Add headers
    request.headers['Accept'] = 'application/json';
    request.headers['Content-Type'] = 'multipart/form-data';

    // Add text fields
    request.fields['is_company'] = company.isCompany ?? "0";
    request.fields['name'] = company.name ?? '';
    request.fields['email'] = company.email ?? '';
    request.fields['phone'] = company.mobile_number ?? '';
    request.fields['password'] = company.password ?? '';
    request.fields['city_id'] = company.cityId ?? '';
    request.fields['latitude'] = company.latitude ?? '';
    request.fields['longitude'] = company.longitude ?? '';

    request.fields['activity'] = company.activity ?? '';
    request.fields['code_number'] = company.code_number ?? '';
    request.fields['landline_number'] = company.landline_number ?? '';
    request.fields['owner'] = company.owner ?? '';
    request.fields['responsible_name'] = company.responsible_name ?? '';
    request.fields['device_token'] = company.deviceToken ?? '';

    // Add files if they exist
    if (company.document_1 != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'document_1',
        company.document_1!.path,
      ));
    }
    if (company.document_2 != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'document_2',
        company.document_2!.path,
      ));
    }
    if (company.document_3 != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'document_3',
        company.document_3!.path,
      ));
    }

    try {
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        final jsonResponse = jsonDecode(responseBody);
        log("Response Body: $jsonResponse");
        if (jsonResponse['message'] == "Client registered successfully") {

          emit(RegAuthSuccess('Client registered successfully'));
          log("User registered successfully");

        } else {
          // Handle unexpected success response
          emit(AuthFailure("Unexpected response: ${jsonResponse['message']}"));
          log("Unexpected response: ${jsonResponse['message']}");

        }
      } else if (response.statusCode == 422) {
        final jsonResponse = jsonDecode(responseBody);
        String errorMessage = jsonResponse['message'] ?? 'Validation error';
        if (jsonResponse['errors'] != null) {
          errorMessage += '\nErrors: ${jsonResponse['errors'].toString()}';
        }
        emit(AuthFailure(errorMessage));
      } else {
        final jsonResponse = jsonDecode(responseBody);
        log("${responseBody}");
        emit(AuthFailure('Failed to register company. Status code: ${response.statusCode}'));
      }
    } catch (e) {
      emit(AuthFailure('Error occurred: $e'));
    }
  }



  Future<void> registerWorker(UserModel user) async {
    emit(AuthLoading()); // Emit loading state

    final url = Uri.parse("$BASE_URL$REGISTER_worker");
    final response = await http.post(
      url,
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      // Success case
      final responseBody = jsonDecode(response.body);

      if (responseBody['code'] == 201) {
        // Extract user data and token
        final workerData = responseBody['worker'];
        final token = responseBody['token'];

        // Emit success state with user data and token
        emit(RegAuthSuccess('Worker registered successfully ',));

        log("User registered successfully");
      } else {
        // Handle unexpected success response
        emit(AuthFailure("Unexpected response: ${responseBody['message']}"));
        log("Unexpected response: ${responseBody['message']}");
      }
    } else if (response.statusCode == 422) {
      // Failure case (validation errors)
      final responseBody = jsonDecode(response.body);

      if (responseBody['errors'] != null) {
        String errorMessage = 'The email or phone has already been taken';

        // Check for email error
        if (responseBody['errors']['email'] != null) {
          errorMessage = 'The email has already been taken.';
          log("The email has already been taken.");
        }

        // Check for phone error
        if (responseBody['errors']['phone'] != null) {
          if (errorMessage.isNotEmpty) {
            errorMessage += '\n'; // Add a newline if both errors are present
          }
          errorMessage += 'The phone number has already been taken.';
          log("The phone number has already been taken.");
        }

        // Emit failure state with the error message
        emit(AuthFailure(responseBody['message']));
        log("Failed to register user. Please try again.");
      } else {
        // Handle unexpected error response
        emit(AuthFailure("Failed to register user. Please try again."));
        log("Failed to register user. Unexpected error: ${response.body}");
      }
    } else {
      // Handle other failure cases
      emit(AuthFailure(
          "Failed to register user. Status code: ${response.statusCode}"));
      log("Failed to register user. Status code: ${response.statusCode}");
      log("Response body: ${response.body}");
    }
  }

  Future<void> registerCompanyWorker(CompanyModel company) async {
    emit(AuthLoading());

    final url = Uri.parse("$BASE_URL$REGISTER_Company_workers");
    var request = http.MultipartRequest('POST', url);

    // Add headers
    request.headers['Accept'] = 'application/json';
    request.headers['Content-Type'] = 'multipart/form-data';

    // Add text fields
    request.fields['name'] = company.name ?? '';
    request.fields['activity'] = company.activity ?? '';
    request.fields['code_number'] = company.code_number ?? '';
    request.fields['email'] = company.email ?? '';
    request.fields['mobile_number'] = company.mobile_number ?? '';
    request.fields['landline_number'] = company.landline_number ?? '';
    request.fields['owner'] = company.owner ?? '';
    request.fields['responsible_name'] = company.responsible_name ?? '';
    request.fields['device_token'] = company.deviceToken ?? '';

    // Add files if they exist
    if (company.document_1 != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'document_1',
        company.document_1!.path,
      ));
    }
    if (company.document_2 != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'document_2',
        company.document_2!.path,
      ));
    }
    if (company.document_3 != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'document_3',
        company.document_3!.path,
      ));
    }

    try {
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(responseBody);
        if (jsonResponse['code'] == 201) {
          emit(RegAuthSuccess('Company registered successfully'));
        } else {
          emit(AuthFailure(jsonResponse['message'] ?? 'Registration failed'));
        }
      } else if (response.statusCode == 422) {
        final jsonResponse = jsonDecode(responseBody);
        String errorMessage = jsonResponse['message'] ?? 'Validation error';
        if (jsonResponse['errors'] != null) {
          errorMessage += '\nErrors: ${jsonResponse['errors'].toString()}';
        }
        emit(AuthFailure(errorMessage));
      } else {
        log("${response.statusCode}");
        emit(AuthFailure('Failed to register company. Status code: ${response.statusCode}'));
      }
    } catch (e) {
      emit(AuthFailure('Error occurred: $e'));
    }
  }


  Future<void> loginUser(UserModel user, BuildContext context) async {
    emit(AuthLoading());
    try {
      log("Call API===>>>>>>");
      final url = Uri.parse("$BASE_URL$LOGIN");
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode(user.toJson()),
      );

      // log("Response: ${response.body}");
      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        log("Response Body: $responseBody");

        if (responseBody["status"] == true && responseBody["data"] != null) {
          _token = responseBody["data"]["token"];
          name = responseBody["data"]["client"]["name"];
          email = responseBody["data"]["client"]["email"];
          phone = responseBody["data"]["client"]["phone"];
          cityId = responseBody["data"]["client"]["city_id"];
          countryId = responseBody["data"]["client"]["country_id"];
          long = responseBody["data"]["client"]["longitude"];
          lat = responseBody["data"]["client"]["latitude"];
          _currency = responseBody["data"]["currency"];
          isCompany = responseBody["data"]["client"]["is_company"].toString();

          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString("name", name ?? "");
          await prefs.setString("email", email ?? "");
          await prefs.setString("phone", phone ?? "");
          await prefs.setString("token", _token ?? "");
          await prefs.setInt("city_id", cityId ?? 1);
          await prefs.setInt("country_id", countryId ?? 1);
          await prefs.setDouble("long", long ?? 1.0);
          await prefs.setDouble("lat", lat ?? 1.0);
          await prefs.setBool("IsSignInDone", true);
          await prefs.setBool("worker", false);
          await prefs.setBool("client", true);
          await prefs.setString("currency", _currency ?? "");
          await prefs.setString("is_company", isCompany ?? "");

          worker=prefs.getBool("worker");
          client=prefs.getBool("client");
          token = prefs.getString("token");
          city_id = prefs.getInt("city_id");
          country_id = prefs.getInt("country_id");
          longitude = prefs.getDouble("long");
          latitude = prefs.getDouble("lat");
          currency = prefs.getString("currency");
          is_company = prefs.getString("is_company");

          log("Token Saved: $token");
          log("is_company: $is_company");
          emit(AuthSuccess("Login successful"));
        } else {
          log("Invalid response: ${responseBody["msg"] ?? "No data"}");
          emit(AuthFailure(responseBody["msg"] ?? "Email or Password is incorrect"));
        }
      } else {
        log("HTTP Error: ${response.body}");
        emit(AuthFailure("Login failed"));
      }
    } catch (e, stackTrace) {
      log("Exception: $e");
      log("StackTrace: $stackTrace");
      emit(AuthFailure("Something went wrong. Please try again."));
    }
  }
  Future<void> loginWorker(UserModel user, BuildContext context) async {
    emit(AuthLoading());
    try {
      log("Call API===>>>>>>");
      final url = Uri.parse("$BASE_URL$LOGIN_worker");
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode(user.toJson()),
      );

      // log("Response: ${response.body}");
      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        log("Response Body: $responseBody");

        if (responseBody["status"] == true && responseBody["data"] != null) {
          _token = responseBody["data"]["token"];
          name = responseBody["data"]["worker"]["name"];
          email = responseBody["data"]["worker"]["email"];
          phone = responseBody["data"]["worker"]["phone"];
          id_number = responseBody["data"]["worker"]["id_number"];
          cityId = responseBody["data"]["worker"]["city_id"];
          countryId = responseBody["data"]["worker"]["country_id"];
          long = responseBody["data"]["worker"]["longitude"];
          lat = responseBody["data"]["worker"]["latitude"];
          _currency = responseBody["data"]["currency"];
          responseBody["data"]["worker"]["company"] == null ?  null :company_name = responseBody["data"]["worker"]["company"]["name"];

          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString("name", name ?? "");
          await prefs.setString("email", email ?? "");
          await prefs.setString("phone", phone ?? "");
          await prefs.setString("token", _token ?? "");
          await prefs.setInt("city_id", cityId ?? 1);
          await prefs.setInt("country_id", countryId ?? 1);
          await prefs.setDouble("long", long ?? 1.0);
          await prefs.setDouble("lat", lat ?? 1.0);
          await prefs.setBool("IsSignInDone", true);
          await prefs.setBool("worker", true);
          await prefs.setBool("client", false);
          await prefs.setString("currency", _currency ?? "");
          await prefs.setString("company_name", company_name ?? "");

          worker=prefs.getBool("worker");
          client=prefs.getBool("client");
          token = prefs.getString("token");
          city_id = prefs.getInt("city_id");
          country_id = prefs.getInt("country_id");
          longitude = prefs.getDouble("long");
          latitude = prefs.getDouble("lat");
          currency = prefs.getString("currency");
          companyName = prefs.getString("company_name");
          log("Token Saved: $token");
          emit(AuthSuccess("Login successful"));
        } else {
          log("Invalid response: ${responseBody["msg"] ?? "No data"}");
          emit(AuthFailure(responseBody["msg"] ?? "Email or Password is incorrect"));
        }
      } else {
        log("HTTP Error: ${response.body}");
        emit(AuthFailure("Login failed"));
      }
    } catch (e, stackTrace) {
      log("Exception: $e");
      log("StackTrace: $stackTrace");
      emit(AuthFailure("Something went wrong. Please try again."));
    }
  }


  Future<void> socialLoginUser(UserModel user, BuildContext context) async {
    emit(AuthLoading());
    try {
      log("Call API===>>>>>>");
      final url = Uri.parse("$BASE_URL$SOCIALLOGIN");  /// /clients/social/login
      final response = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode(user.toJson()),
      );

      // log("Response: ${response.body}");
      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        log("Response Body: $responseBody");

        if (responseBody["status"] == true && responseBody["data"] != null) {
          _token = responseBody["data"]["token"];
          name = responseBody["data"]["name"];
          email = responseBody["data"]["email"];
          phone = responseBody["data"]["phone"];

          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString("name", name ?? "");
          await prefs.setString("email", email ?? "");
          await prefs.setString("phone", phone ?? "");
          await prefs.setString("token", _token ?? "");
          await prefs.setBool("IsSignInDone", true);

          token = prefs.getString("token");
          log("Token Saved: $token");
          emit(AuthSuccess("Login successful"));
        } else {
          log("Invalid response: ${responseBody["msg"] ?? "No data"}");
          emit(AuthFailure(responseBody["msg"] ?? "Email or Password is incorrect"));
        }
      } else {
        log("HTTP Error: ${response.body}");
        emit(AuthFailure("Login failed"));
      }
    } catch (e, stackTrace) {
      log("Exception: $e");
      log("StackTrace: $stackTrace");
      emit(AuthFailure("Something went wrong. Please try again."));
    }
  }

}