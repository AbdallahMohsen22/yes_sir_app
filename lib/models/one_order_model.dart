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
  Order? order;
  Tax? tax;

  Data({this.order, this.tax});

  Data.fromJson(Map<String, dynamic> json) {
    order = json['order'] != null ? Order.fromJson(json['order']) : null;
    tax = json['tax'] != null ? Tax.fromJson(json['tax']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (order != null) {
      data['order'] = order!.toJson();
    }
    if (tax != null) {
      data['tax'] = tax!.toJson();
    }
    return data;
  }
}

class Order {
  int? id;
  int? tradeId;
  int? clientId;
  int? workerId;
  String? visitPrice;
  String? status;
  String? photo;
  String? note;
  dynamic cancellationReason;
  dynamic couponId;
  dynamic couponAmount;
  String? createdAt;
  String? updatedAt;
  String? totalPrice;
  String? visitDate;
  String? visitTime;
  dynamic realAddress;
  String? lat;
  String? lng;
  int? workerApproval;
  int? cityId;
  int? countryId;
  dynamic finishedAt;
  int? canAddProduct;
  int? addToReport;
  String? endWorkerPhoto;
  dynamic workerNote;
  City? city; // Added city field
  List<Service>? services;
  List<Log>? logs;
  Worker? worker;
  Client? client;
  Trade? trade;
  List<Product>? products;

  Order({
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
    this.canAddProduct,
    this.addToReport,
    this.endWorkerPhoto,
    this.workerNote,
    this.city, // Added to constructor
    this.services,
    this.logs,
    this.worker,
    this.client,
    this.trade,
    this.products,
  });

  Order.fromJson(Map<String, dynamic> json) {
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
    canAddProduct = json['can_add_product'];
    addToReport = json['add_to_report'];
    endWorkerPhoto = json['end_worker_photo'];
    workerNote = json['worker_note'];
    city = json['city'] != null ? City.fromJson(json['city']) : null; // Added city parsing
    if (json['services'] != null) {
      services = <Service>[];
      json['services'].forEach((v) {
        services!.add(Service.fromJson(v));
      });
    }
    if (json['logs'] != null) {
      logs = <Log>[];
      json['logs'].forEach((v) {
        logs!.add(Log.fromJson(v));
      });
    }
    worker = json['worker'] != null ? Worker.fromJson(json['worker']) : null;
    client = json['client'] != null ? Client.fromJson(json['client']) : null;
    trade = json['trade'] != null ? Trade.fromJson(json['trade']) : null;
    if (json['products'] != null) {
      products = <Product>[];
      json['products'].forEach((v) {
        products!.add(Product.fromJson(v));
      });
    }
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
    data['can_add_product'] = canAddProduct;
    data['add_to_report'] = addToReport;
    data['end_worker_photo'] = endWorkerPhoto;
    data['worker_note'] = workerNote;
    if (city != null) {
      data['city'] = city!.toJson(); // Added city to JSON
    }
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    if (logs != null) {
      data['logs'] = logs!.map((v) => v.toJson()).toList();
    }
    if (worker != null) {
      data['worker'] = worker!.toJson();
    }
    if (client != null) {
      data['client'] = client!.toJson();
    }
    if (trade != null) {
      data['trade'] = trade!.toJson();
    }
    if (products != null) {
      data['products'] = products!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

// Added City class
class City {
  int? id;
  String? titleEn;
  String? titleAr;
  int? countryId;
  String? createdAt;
  String? updatedAt;

  City({
    this.id,
    this.titleEn,
    this.titleAr,
    this.countryId,
    this.createdAt,
    this.updatedAt,
  });

  City.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    titleEn = json['title_en'];
    titleAr = json['title_ar'];
    countryId = json['country_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title_en'] = titleEn;
    data['title_ar'] = titleAr;
    data['country_id'] = countryId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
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
  dynamic categoryId;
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

class Worker {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? photo;
  String? idNumber;
  dynamic idPhoto;
  dynamic emailVerifiedAt;
  int? active;
  dynamic verifyCode;
  String? deviceToken;
  dynamic zipcode;
  dynamic address1;
  dynamic address2;
  int? wallet;
  int? cityId;
  int? countryId;
  double? latitude;
  double? longitude;
  int? isOpen;
  dynamic currentOrder;
  dynamic birthDate;
  dynamic rememberToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  int? tradeId;
  double? rate;

  Worker({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.photo,
    this.idNumber,
    this.idPhoto,
    this.emailVerifiedAt,
    this.active,
    this.verifyCode,
    this.deviceToken,
    this.zipcode,
    this.address1,
    this.address2,
    this.wallet,
    this.cityId,
    this.countryId,
    this.latitude,
    this.longitude,
    this.isOpen,
    this.currentOrder,
    this.birthDate,
    this.rememberToken,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.tradeId,
    this.rate,
  });

  Worker.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    photo = json['photo'];
    idNumber = json['id_number'];
    idPhoto = json['id_photo'];
    emailVerifiedAt = json['email_verified_at'];
    active = json['active'];
    verifyCode = json['verify_code'];
    deviceToken = json['device_token'];
    zipcode = json['zipcode'];
    address1 = json['address_1'];
    address2 = json['address_2'];
    wallet = json['wallet'];
    cityId = json['city_id'];
    countryId = json['country_id'];
    latitude = json['latitude']?.toDouble();
    longitude = json['longitude']?.toDouble();
    isOpen = json['is_open'];
    currentOrder = json['current_order'];
    birthDate = json['birth_date'];
    rememberToken = json['remember_token'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    tradeId = json['trade_id'];
    rate = json['rate']?.toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    data['photo'] = photo;
    data['id_number'] = idNumber;
    data['id_photo'] = idPhoto;
    data['email_verified_at'] = emailVerifiedAt;
    data['active'] = active;
    data['verify_code'] = verifyCode;
    data['device_token'] = deviceToken;
    data['zipcode'] = zipcode;
    data['address_1'] = address1;
    data['address_2'] = address2;
    data['wallet'] = wallet;
    data['city_id'] = cityId;
    data['country_id'] = countryId;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['is_open'] = isOpen;
    data['current_order'] = currentOrder;
    data['birth_date'] = birthDate;
    data['remember_token'] = rememberToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    data['trade_id'] = tradeId;
    data['rate'] = rate;
    return data;
  }
}

class Trade {
  int? id;
  String? titleEn;
  String? titleAr;
  String? photo;
  int? active;
  dynamic displayOrder;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  Trade({
    this.id,
    this.titleEn,
    this.titleAr,
    this.photo,
    this.active,
    this.displayOrder,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  Trade.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    titleEn = json['title_en'];
    titleAr = json['title_ar'];
    photo = json['photo'];
    active = json['active'];
    displayOrder = json['display_order'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title_en'] = titleEn;
    data['title_ar'] = titleAr;
    data['photo'] = photo;
    data['active'] = active;
    data['display_order'] = displayOrder;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}

class Client {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? photo;
  dynamic emailVerifiedAt;
  int? active;
  dynamic verifyCode;
  String? deviceToken;
  dynamic zipcode;
  int? points;
  int? wallet;
  dynamic address1;
  dynamic address2;
  int? cityId;
  dynamic birthDate;
  int? countryId;
  double? latitude;
  double? longitude;
  dynamic rememberToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  double? rate;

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
    this.rate,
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
    rate = json['rate']?.toDouble();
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
    data['rate'] = rate;
    return data;
  }
}

class Log {
  int? id;
  int? orderId;
  String? orderStatus;
  String? status;
  String? changedAt;
  String? changerType;
  int? changerId;
  String? createdAt;
  String? updatedAt;

  Log({
    this.id,
    this.orderId,
    this.orderStatus,
    this.status,
    this.changedAt,
    this.changerType,
    this.changerId,
    this.createdAt,
    this.updatedAt,
  });

  Log.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['order_id'];
    orderStatus = json['order_status'];
    status = json['status'];
    changedAt = json['changed_at'];
    changerType = json['changer_type'];
    changerId = json['changer_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['order_id'] = orderId;
    data['order_status'] = orderStatus;
    data['status'] = status;
    data['changed_at'] = changedAt;
    data['changer_type'] = changerType;
    data['changer_id'] = changerId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Tax {
  String? taxNumber;
  String? commercialRegister;
  String? appName;

  Tax({this.taxNumber, this.commercialRegister, this.appName});

  Tax.fromJson(Map<String, dynamic> json) {
    taxNumber = json['tax_number'];
    commercialRegister = json['commercial_register'];
    appName = json['app_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['tax_number'] = taxNumber;
    data['commercial_register'] = commercialRegister;
    data['app_name'] = appName;
    return data;
  }
}

class Product {
  int? id;
  int? orderId;
  int? workerId;
  String? name;
  dynamic amount;
  String? price;
  int? clientApproved;
  String? createdAt;
  String? updatedAt;

  Product({
    this.id,
    this.orderId,
    this.workerId,
    this.name,
    this.amount,
    this.price,
    this.clientApproved,
    this.createdAt,
    this.updatedAt,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['order_id'];
    workerId = json['worker_id'];
    name = json['name'];
    amount = json['amount'];
    price = json['price'];
    clientApproved = json['client_approved'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['order_id'] = orderId;
    data['worker_id'] = workerId;
    data['name'] = name;
    data['amount'] = amount;
    data['price'] = price;
    data['client_approved'] = clientApproved;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}