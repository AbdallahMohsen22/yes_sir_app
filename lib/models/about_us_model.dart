class AboutUsModel {
  bool? status;
  int? code;
  String? msg;
  AboutUsData? data;

  AboutUsModel({this.status, this.code, this.msg, this.data});

  AboutUsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    code = json['code'];
    msg = json['msg'];
    data = json['data'] != null ? AboutUsData.fromJson(json['data']) : null;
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

class AboutUsData {
  int? id;
  String? address;
  String? facebook;
  String? instagram;
  String? whatsapp;
  String? email;
  String? phone;
  String? aboutUs;
  double? latitude;
  double? longitude;
  String? ourVision;
  String? website;
  String? createdAt;
  String? updatedAt;

  AboutUsData({
    this.id,
    this.address,
    this.facebook,
    this.instagram,
    this.whatsapp,
    this.email,
    this.phone,
    this.aboutUs,
    this.latitude,
    this.longitude,
    this.ourVision,
    this.website,
    this.createdAt,
    this.updatedAt,
  });

  AboutUsData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    address = json['address'];
    facebook = json['facebook'];
    instagram = json['instagram'];
    whatsapp = json['whatsapp'];
    email = json['email'];
    phone = json['phone'];
    aboutUs = json['about_us'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    ourVision = json['our_vision'];
    website = json['website'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['address'] = address;
    data['facebook'] = facebook;
    data['instagram'] = instagram;
    data['whatsapp'] = whatsapp;
    data['email'] = email;
    data['phone'] = phone;
    data['about_us'] = aboutUs;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['our_vision'] = ourVision;
    data['website'] = website;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}