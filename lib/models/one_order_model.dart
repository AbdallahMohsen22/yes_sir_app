class OneOrderModel {
  bool? status;
  int? code;
  String? msg;
  Data? data;

  OneOrderModel({this.status, this.code, this.msg, this.data});

  OneOrderModel.fromJson(Map<String, dynamic> json) {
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
  int? tradeId;
  int? clientId;
  int? workerId;
  String? visitPrice;
  String? status;
  String? photo;
  String? note;
  String? cancellationReason;
  int? couponId;
  String? couponAmount;
  String? createdAt;
  String? updatedAt;
  String? totalPrice;
  String? visitDate;
  String? visitTime;
  String? realAddress;
  String? lat;
  String? lng;
  int? workerApproval;
  int? cityId;
  int? countryId;
  String? finishedAt;
  List<Service>? services;
  Client? client;

  Data({
    this.id,
    this.tradeId,
    this.clientId,
    this.workerId,
    this.visitPrice,
    this.status,
    this.photo,
    this.note,
    this.cancellationReason,
    this.couponId,
    this.couponAmount,
    this.createdAt,
    this.updatedAt,
    this.totalPrice,
    this.visitDate,
    this.visitTime,
    this.realAddress,
    this.lat,
    this.lng,
    this.workerApproval,
    this.cityId,
    this.countryId,
    this.finishedAt,
    this.services,
    this.client,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    tradeId = json['trade_id'];
    clientId = json['client_id'];
    workerId = json['worker_id'];
    visitPrice = json['visit_price'];
    status = json['status'];
    photo = json['photo'];
    note = json['note'];
    cancellationReason = json['cancellation_reason'];
    couponId = json['coupon_id'];
    couponAmount = json['coupon_amount'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    totalPrice = json['total_price'];
    visitDate = json['visit_date'];
    visitTime = json['visit_time'];
    realAddress = json['real_address'];
    lat = json['lat'];
    lng = json['lng'];
    workerApproval = json['worker_approval'];
    cityId = json['city_id'];
    countryId = json['country_id'];
    finishedAt = json['finished_at'];
    if (json['services'] != null) {
      services = <Service>[];
      json['services'].forEach((v) {
        services!.add(Service.fromJson(v));
      });
    }
    client = json['client'] != null ? Client.fromJson(json['client']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['trade_id'] = tradeId;
    data['client_id'] = clientId;
    data['worker_id'] = workerId;
    data['visit_price'] = visitPrice;
    data['status'] = status;
    data['photo'] = photo;
    data['note'] = note;
    data['cancellation_reason'] = cancellationReason;
    data['coupon_id'] = couponId;
    data['coupon_amount'] = couponAmount;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['total_price'] = totalPrice;
    data['visit_date'] = visitDate;
    data['visit_time'] = visitTime;
    data['real_address'] = realAddress;
    data['lat'] = lat;
    data['lng'] = lng;
    data['worker_approval'] = workerApproval;
    data['city_id'] = cityId;
    data['country_id'] = countryId;
    data['finished_at'] = finishedAt;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    if (client != null) {
      data['client'] = client!.toJson();
    }
    return data;
  }
}

class Service {
  int? id;
  String? photo;
  String? titleEn;
  String? titleAr;
  int? active;
  int? tradeId;
  int? categoryId;
  String? createdAt;
  String? updatedAt;
  String? descriptionEn;
  String? descriptionAr;
  Pivot? pivot;

  Service({
    this.id,
    this.photo,
    this.titleEn,
    this.titleAr,
    this.active,
    this.tradeId,
    this.categoryId,
    this.createdAt,
    this.updatedAt,
    this.descriptionEn,
    this.descriptionAr,
    this.pivot,
  });

  Service.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    photo = json['photo'];
    titleEn = json['title_en'];
    titleAr = json['title_ar'];
    active = json['active'];
    tradeId = json['trade_id'];
    categoryId = json['category_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    descriptionEn = json['description_en'];
    descriptionAr = json['description_ar'];
    pivot = json['pivot'] != null ? Pivot.fromJson(json['pivot']) : null;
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
    data['description_en'] = descriptionEn;
    data['description_ar'] = descriptionAr;
    if (pivot != null) {
      data['pivot'] = pivot!.toJson();
    }
    return data;
  }
}

class Pivot {
  int? clientOrderId;
  int? serviceId;
  int? quantity;
  String? price;

  Pivot({
    this.clientOrderId,
    this.serviceId,
    this.quantity,
    this.price,
  });

  Pivot.fromJson(Map<String, dynamic> json) {
    clientOrderId = json['client_order_id'];
    serviceId = json['service_id'];
    quantity = json['quantity'];
    price = json['price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['client_order_id'] = clientOrderId;
    data['service_id'] = serviceId;
    data['quantity'] = quantity;
    data['price'] = price;
    return data;
  }
}

class Client {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? photo;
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
  String? birthDate;
  int? countryId;
  double? latitude;
  double? longitude;
  dynamic rememberToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  Client({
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
    this.birthDate,
    this.countryId,
    this.latitude,
    this.longitude,
    this.rememberToken,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  Client.fromJson(Map<String, dynamic> json) {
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
    birthDate = json['birth_date'];
    countryId = json['country_id'];
    latitude = json['latitude']?.toDouble();
    longitude = json['longitude']?.toDouble();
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