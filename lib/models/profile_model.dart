class ProfileModel {
  bool? status;
  int? code;
  String? msg;
  Data? data;

  ProfileModel({this.status, this.code, this.msg, this.data});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    code = json['code'];
    msg = json['msg'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['code'] = code;
    data['msg'] = msg;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? name;
  String? email;
  String? phone;
  dynamic photo;
  String? emailVerifiedAt;
  int? active;
  dynamic verifyCode;
  String? deviceToken;
  String? zipcode;
  int? points;
  int? wallet;
  dynamic address1;
  dynamic address2;
  int? cityId;
  int? tradeId;
  String? idNumber;
  String? birthDate;
  int? countryId;
  double? latitude;
  double? longitude;
  dynamic rememberToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  Data({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.photo,
    this.emailVerifiedAt,
    this.active,
    this.verifyCode,
    this.deviceToken,
    this.zipcode,
    this.points,
    this.wallet,
    this.address1,
    this.address2,
    this.cityId,
    this.tradeId,
    this.idNumber,
    this.birthDate,
    this.countryId,
    this.latitude,
    this.longitude,
    this.rememberToken,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    photo = json['photo'];
    emailVerifiedAt = json['email_verified_at'];
    active = json['active'];
    verifyCode = json['verify_code'];
    deviceToken = json['device_token'];
    zipcode = json['zipcode'];
    points = json['points'];
    wallet = json['wallet'];
    address1 = json['address_1'];
    address2 = json['address_2'];
    cityId = json['city_id'];
    tradeId = json['trade_id'];
    idNumber = json['id_number'];
    birthDate = json['birth_date'];
    countryId = json['country_id'];
    latitude = json['latitude']?.toDouble(); // Ensure latitude is a double
    longitude = json['longitude']?.toDouble(); // Ensure longitude is a double
    rememberToken = json['remember_token'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    data['photo'] = photo;
    data['email_verified_at'] = emailVerifiedAt;
    data['active'] = active;
    data['verify_code'] = verifyCode;
    data['device_token'] = deviceToken;
    data['zipcode'] = zipcode;
    data['points'] = points;
    data['wallet'] = wallet;
    data['address_1'] = address1;
    data['address_2'] = address2;
    data['city_id'] = cityId;
    data['trade_id'] = tradeId;
    data['id_number'] = idNumber;
    data['birth_date'] = birthDate;
    data['country_id'] = countryId;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['remember_token'] = rememberToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
