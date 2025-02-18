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
  List<Service>? services;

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
    this.services,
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
    if (json['services'] != null) {
      services = <Service>[];
      json['services'].forEach((v) {
        services!.add(Service.fromJson(v));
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