class CreateOrderResponse {
  bool? status;
  int? code;
  String? msg;
  OrderData? data;

  CreateOrderResponse({this.status, this.code, this.msg, this.data});

  CreateOrderResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    code = json['code'];
    msg = json['msg'];
    data = json['data'] != null ? OrderData.fromJson(json['data']) : null;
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

class OrderData {
  int? tradeId;
  int? clientId;
  String? note;
  String? photo;
  int? visitPrice;
  int? totalPrice;
  String? updatedAt;
  String? createdAt;
  int? id;
  List<Service>? services;

  OrderData({
    this.tradeId,
    this.clientId,
    this.note,
    this.photo,
    this.visitPrice,
    this.totalPrice,
    this.updatedAt,
    this.createdAt,
    this.id,
    this.services,
  });

  OrderData.fromJson(Map<String, dynamic> json) {
    tradeId = json['trade_id'];
    clientId = json['client_id'];
    note = json['note'];
    photo = json['photo'];
    visitPrice = json['visit_price'];
    totalPrice = json['total_price'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
    if (json['services'] != null) {
      services = <Service>[];
      json['services'].forEach((v) {
        services!.add(Service.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['trade_id'] = tradeId;
    data['client_id'] = clientId;
    data['note'] = note;
    data['photo'] = photo;
    data['visit_price'] = visitPrice;
    data['total_price'] = totalPrice;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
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