class AllOrdersModel {
  bool? status;
  int? code;
  String? msg;
  List<Data>? data;

  AllOrdersModel({this.status, this.code, this.msg, this.data});

  AllOrdersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    code = json['code'];
    msg = json['msg'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['code'] = code;
    data['msg'] = msg;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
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
    return data;
  }
}