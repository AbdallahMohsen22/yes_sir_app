import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yes_sir/shared/shared/constants.dart';
import 'dart:convert';
import '../models/profile_model.dart';
import '../models/user_model.dart';
import '../shared/shared/Network/end_points.dart';

///clients
Future<ProfileModel> fetchProfileClient() async {
  String? token;

  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$PROFILE_client");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("Profile Client ==>>$jsonResponse" );
    return ProfileModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load profile");
  }
}

Future<void> updateProfileServiceClient(UserModel profile, String imagePath) async {
  String? token, name, phone;

  // الحصول على الـ Token من SharedPreferences
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });

  // إعداد رابط API
  final url = Uri.parse("$BASE_URL$UPDATE_PROFILE_CLIENT");

  // إنشاء طلب Multipart
  var request = http.MultipartRequest('POST', url);

  // إضافة الـ Authorization Header
  request.headers['Authorization'] = 'Bearer $token';
  request.headers['Accept'] = 'application/json';

  // إضافة الصورة إذا كانت موجودة
  if (imagePath.isNotEmpty) {
    request.files.add(await http.MultipartFile.fromPath('photo', imagePath));
  }

  // إضافة البيانات النصية
  request.fields['name'] = profile.name ?? '';
  request.fields['email'] = profile.email ?? '';
  request.fields['phone'] = profile.phone ?? '';
  request.fields['city_id'] = profile.cityId ?? '';
  request.fields['country_id'] = profile.countryId ?? '';
  request.fields['longitude'] = profile.longitude ?? '';
  request.fields['latitude'] = profile.latitude ?? '';

  // إرسال الطلب
  final response = await request.send();

  // قراءة استجابة الخادم
  final responseBody = await http.Response.fromStream(response);

  if (response.statusCode == 200) {
    final responseData = jsonDecode(responseBody.body);
    log("Client updated successfully ==>> ${responseData} ");

    name = responseData['data']['name'];
    phone = responseData['data']['phone'];
    longitude= responseData['data']['longitude'];
    latitude= responseData['data']['latitude'];
    city_id= responseData['data']['city_id'];
    country_id= responseData['data']['country_id'];

    // تحديث SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", name!);
    await prefs.setInt("city_id", city_id ?? 1);
    await prefs.setInt("country_id", country_id ?? 1);
    await prefs.setDouble("long", longitude ?? 1.0);
    await prefs.setDouble("lat", latitude ?? 1.0);
  } else {
    print("Failed to update profile: ${responseBody.body}");
  }
}

///workers
Future<ProfileModel> fetchProfileWorker() async {
  String? token;

  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });
  final url = Uri.parse("$BASE_URL$PROFILE_worker");
  final response = await http.get(url, headers: {
    "Accept": "application/json",
    'Authorization': 'Bearer $token'
  });

  if (response.statusCode == 200) {
    final jsonResponse = jsonDecode(response.body);
    log("Profile Worker ==>>$jsonResponse" );
    return ProfileModel.fromJson(jsonResponse);
  } else {
    throw Exception("Failed to load profile");
  }
}

Future<void> updateProfileServiceWorker(UserModel profile, String imagePath) async {
  String? token, name, phone;

  // الحصول على الـ Token من SharedPreferences
  await SharedPreferences.getInstance().then((value) {
    token = value.getString("token");
  });

  // إعداد رابط API
  final url = Uri.parse("$BASE_URL$UPDATE_PROFILE_worker");

  // إنشاء طلب Multipart
  var request = http.MultipartRequest('POST', url);

  // إضافة الـ Authorization Header
  request.headers['Authorization'] = 'Bearer $token';
  request.headers['Accept'] = 'application/json';

  // إضافة الصورة إذا كانت موجودة
  if (imagePath.isNotEmpty) {
    request.files.add(await http.MultipartFile.fromPath('photo', imagePath));
  }

  // إضافة البيانات النصية
  request.fields['name'] = profile.name ?? '';
  request.fields['email'] = profile.email ?? '';
  request.fields['phone'] = profile.phone ?? '';
  request.fields['city_id'] = profile.cityId ?? '';
  request.fields['country_id'] = profile.countryId ?? '';
  request.fields['longitude'] = profile.longitude ?? '';
  request.fields['latitude'] = profile.latitude ?? '';
  request.fields['id_number'] = profile.idNumber ?? '';
  request.fields['trade_id'] = profile.tradeId ?? '';
  // إرسال الطلب
  final response = await request.send();

  // قراءة استجابة الخادم
  final responseBody = await http.Response.fromStream(response);

  if (response.statusCode == 200) {

    final responseData = jsonDecode(responseBody.body);
    log("Worker updated successfully ==>> ${responseData} ");
    name = responseData['data']['name'];
    phone = responseData['data']['phone'];
    longitude= responseData['data']['longitude'];
    latitude= responseData['data']['latitude'];
    city_id= responseData['data']['city_id'];
    country_id= responseData['data']['country_id'];

    // تحديث SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", name!);
    await prefs.setInt("city_id", city_id ?? 1);
    await prefs.setInt("country_id", country_id ?? 1);
    await prefs.setDouble("long", longitude ?? 1.0);
    await prefs.setDouble("lat", latitude ?? 1.0);
  } else {
    print("Failed to update profile: ${responseBody.body}");
  }
}

Future<void> deleteProfileService() async {
  String? token;

  // Retrieve the token from SharedPreferences
  SharedPreferences prefs = await SharedPreferences.getInstance();
  token = prefs.getString("token");

  // API endpoint for deleting the profile
  final url = Uri.parse("$BASE_URL/delete/profile");

  // Create the HTTP request
  final response = await http.post(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    },
  );

  if (response.statusCode == 200) {
    log("Profile deleted: ${response.body}");
  } else {
    throw Exception("Failed to delete profile: ${response.body}");
  }
}

