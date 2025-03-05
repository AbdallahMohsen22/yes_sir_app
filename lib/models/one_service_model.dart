import 'package:hive/hive.dart';

part 'one_service_model.g.dart'; // Hive generated file

@HiveType(typeId: 0) // Define Hive type
class ServiceModel extends HiveObject {
  @HiveField(0) // Field 0
  bool? status;

  @HiveField(1) // Field 1
  int? code;

  @HiveField(2)
  String? msg;

  @HiveField(3)
  ServiceData? data;

  ServiceModel({this.status, this.code, this.msg, this.data});

  // Factory for parsing JSON response
  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      status: json['status'],
      code: json['code'],
      msg: json['msg'],
      data: json['data'] != null ? ServiceData.fromJson(json['data']) : null,
    );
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

@HiveType(typeId: 1)
class ServiceData extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? photo;

  @HiveField(2)
  String? titleEn;

  @HiveField(3)
  String? titleAr;

  @HiveField(4)
  int? active;

  @HiveField(5)
  int? tradeId;

  @HiveField(6)
  int? categoryId;

  @HiveField(7)
  String? createdAt;

  @HiveField(8)
  String? updatedAt;

  @HiveField(9)
  List<City>? cities;

  @HiveField(10)
  int? quantity;

  @HiveField(11)
  String? description_en;

  @HiveField(12)
  String? description_ar;

  @HiveField(13)
  int? price; // Ensure this field exists

  ServiceData({
    this.id,
    this.photo,
    this.titleEn,
    this.titleAr,
    this.active,
    this.tradeId,
    this.categoryId,
    this.createdAt,
    this.updatedAt,
    this.cities,
    this.quantity,
    this.description_en,
    this.description_ar,
    this.price, // Ensure this field is included in the constructor
  });

  factory ServiceData.fromJson(Map<String, dynamic> json) {
    return ServiceData(
      id: json['id'],
      photo: json['photo'],
      titleEn: json['title_en'],
      titleAr: json['title_ar'],
      active: json['active'],
      tradeId: json['trade_id'],
      categoryId: json['category_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      description_en: json['description_en'],
      description_ar: json['description_ar'],
      cities: json['cities'] != null
          ? List<City>.from(json['cities'].map((x) => City.fromJson(x)))
          : null,
      quantity: json['quantity'] ?? 1,
      price: json['price'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['photo'] = photo;
    data['title_en'] = titleEn;
    data['title_ar'] = titleAr;
    data['active'] = active;
    data['trade_id'] = tradeId;
    data['category_id'] = categoryId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['description_ar'] = description_ar;
    data['description_en'] = description_en;
    data['price'] = price;
    if (cities != null) {
      data['cities'] = cities!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

@HiveType(typeId: 2)
class City extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? titleEn;

  @HiveField(2)
  String? titleAr;

  @HiveField(3)
  int? countryId;

  @HiveField(4)
  String? createdAt;

  @HiveField(5)
  String? updatedAt;

  @HiveField(6)
  Pivot? pivot; // Ensure this property exists

  City({
    this.id,
    this.titleEn,
    this.titleAr,
    this.countryId,
    this.createdAt,
    this.updatedAt,
    this.pivot,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'],
      titleEn: json['title_en'],
      titleAr: json['title_ar'],
      countryId: json['country_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      pivot: json['pivot'] != null ? Pivot.fromJson(json['pivot']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title_en'] = titleEn;
    data['title_ar'] = titleAr;
    data['country_id'] = countryId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (pivot != null) {
      data['pivot'] = pivot!.toJson();
    }
    return data;
  }
}

@HiveType(typeId: 3)
class Pivot extends HiveObject {
  @HiveField(0)
  int? serviceId;

  @HiveField(1)
  int? cityId;

  @HiveField(2)
  int? price;

  Pivot({this.serviceId, this.cityId, this.price});

  factory Pivot.fromJson(Map<String, dynamic> json) {
    return Pivot(
      serviceId: json['service_id'],
      cityId: json['city_id'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['service_id'] = serviceId;
    data['city_id'] = cityId;
    data['price'] = price;
    return data;
  }
}