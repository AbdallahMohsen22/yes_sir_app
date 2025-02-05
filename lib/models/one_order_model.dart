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
  int? clientId;
  int? deliveryPrice;
  Null deliveryId;
  int? deliveryType;
  int? paidType;
  Null description;
  Null photo;
  String? price;
  String? date;
  int? seen;
  int? type;
  int? status;
  Null latitude;
  Null longitude;
  int? addressId;
  Null couponId;
  Null couponAmount;
  String? priceAfterOffer;
  String? createdAt;
  String? updatedAt;
  Null deletedAt;
  int? isPaid;
  int? decrement;
  int? isReturned;
  int? pointsAdd;
  int? amountOfPoints;
  int? amountOfWallet;
  int? donated;
  int? walletAdd;
  Null coupon;
  List<Products>? products;

  Data(
      {this.id,
      this.clientId,
      this.deliveryPrice,
      this.deliveryId,
      this.deliveryType,
      this.paidType,
      this.description,
      this.photo,
      this.price,
      this.date,
      this.seen,
      this.type,
      this.status,
      this.latitude,
      this.longitude,
      this.addressId,
      this.couponId,
      this.couponAmount,
      this.priceAfterOffer,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.isPaid,
      this.decrement,
      this.isReturned,
      this.pointsAdd,
      this.amountOfPoints,
      this.amountOfWallet,
      this.donated,
      this.walletAdd,
      this.coupon,
      this.products});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    clientId = json['client_id'];
    deliveryPrice = json['delivery_price'];
    deliveryId = json['delivery_id'];
    deliveryType = json['delivery_type'];
    paidType = json['paid_type'];
    description = json['description'];
    photo = json['photo'];
    price = json['price'];
    date = json['date'];
    seen = json['seen'];
    type = json['type'];
    status = json['status'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    addressId = json['address_id'];
    couponId = json['coupon_id'];
    couponAmount = json['coupon_amount'];
    priceAfterOffer = json['price_after_offer'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    isPaid = json['is_paid'];
    decrement = json['decrement'];
    isReturned = json['is_returned'];
    pointsAdd = json['points_add'];
    amountOfPoints = json['amount_of_points'];
    amountOfWallet = json['amount_of_wallet'];
    donated = json['donated'];
    walletAdd = json['wallet_add'];
    coupon = json['coupon'];
    if (json['products'] != null) {
      products = <Products>[];
      json['products'].forEach((v) {
        products!.add(Products.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['client_id'] = clientId;
    data['delivery_price'] = deliveryPrice;
    data['delivery_id'] = deliveryId;
    data['delivery_type'] = deliveryType;
    data['paid_type'] = paidType;
    data['description'] = description;
    data['photo'] = photo;
    data['price'] = price;
    data['date'] = date;
    data['seen'] = seen;
    data['type'] = type;
    data['status'] = status;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['address_id'] = addressId;
    data['coupon_id'] = couponId;
    data['coupon_amount'] = couponAmount;
    data['price_after_offer'] = priceAfterOffer;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    data['is_paid'] = isPaid;
    data['decrement'] = decrement;
    data['is_returned'] = isReturned;
    data['points_add'] = pointsAdd;
    data['amount_of_points'] = amountOfPoints;
    data['amount_of_wallet'] = amountOfWallet;
    data['donated'] = donated;
    data['wallet_add'] = walletAdd;
    data['coupon'] = coupon;
    if (products != null) {
      data['products'] = products!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Products {
  int? id;
  String? realPrice;
  String? price;
  String? photo;
  String? title;
  Pivot? pivot;

  Products(
      {this.id,
      this.realPrice,
      this.price,
      this.photo,
      this.title,
      this.pivot});

  Products.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    realPrice = json['real_price'];
    price = json['price'];
    photo = json['photo'];
    title = json['title'];
    pivot = json['pivot'] != null ? Pivot.fromJson(json['pivot']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['real_price'] = realPrice;
    data['price'] = price;
    data['photo'] = photo;
    data['title'] = title;
    if (pivot != null) {
      data['pivot'] = pivot!.toJson();
    }
    return data;
  }
}

class Pivot {
  int? orderId;
  int? productId;
  String? price;
  int? amount;
  int? packaging;
  int? id;

  Pivot(
      {this.orderId,
      this.productId,
      this.price,
      this.amount,
      this.packaging,
      this.id});

  Pivot.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    productId = json['product_id'];
    price = json['price'];
    amount = json['amount'];
    packaging = json['packaging'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order_id'] = orderId;
    data['product_id'] = productId;
    data['price'] = price;
    data['amount'] = amount;
    data['packaging'] = packaging;
    data['id'] = id;
    return data;
  }
}
