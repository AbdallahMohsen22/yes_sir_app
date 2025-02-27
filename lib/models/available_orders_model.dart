class AvailableOrdersModel {
  bool? status;
  int? code;
  String? msg;
  List<AvailableOrderData>? data;

  AvailableOrdersModel({this.status, this.code, this.msg, this.data});

  AvailableOrdersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    code = json['code'];
    msg = json['msg'];
    if (json['data'] != null) {
      data = <AvailableOrderData>[];
      json['data'].forEach((v) {
        data!.add(AvailableOrderData.fromJson(v));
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

class AvailableOrderData {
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

  AvailableOrderData({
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
  });

  AvailableOrderData.fromJson(Map<String, dynamic> json) {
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
    return data;
  }
}