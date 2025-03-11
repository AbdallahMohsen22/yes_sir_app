class NotisCountModel {
  bool? status;
  int? code;
  String? msg;
  int? data;

  NotisCountModel({this.status, this.code, this.msg, this.data});

  NotisCountModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    code = json['code'];
    msg = json['msg'];
    data = json['data'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['code'] = code;
    data['msg'] = msg;
    data['data'] = this.data;
    return data;
  }
}

class NotisModel {
  bool? status;
  int? code;
  String? msg;
  List<Data>? data;

  NotisModel({this.status, this.code, this.msg, this.data});

  NotisModel.fromJson(Map<String, dynamic> json) {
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
  String? title;
  String? body;
  String? notificationFtype;
  String? photo;
  int? countryId;
  int? cityId;
  int? tradeId;
  int? clientOrderId;
  String? createdAt;
  String? updatedAt;
  Pivot? pivot;

  Data({
    this.id,
    this.title,
    this.body,
    this.notificationFtype,
    this.photo,
    this.countryId,
    this.cityId,
    this.tradeId,
    this.clientOrderId,
    this.createdAt,
    this.updatedAt,
    this.pivot,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    body = json['body'];
    notificationFtype = json['notification_ftype'];
    photo = json['photo'];
    countryId = json['country_id'];
    cityId = json['city_id'];
    tradeId = json['trade_id'];
    clientOrderId = json['client_order_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    pivot = json['pivot'] != null ? Pivot.fromJson(json['pivot']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['body'] = body;
    data['notification_ftype'] = notificationFtype;
    data['photo'] = photo;
    data['country_id'] = countryId;
    data['city_id'] = cityId;
    data['trade_id'] = tradeId;
    data['client_order_id'] = clientOrderId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (pivot != null) {
      data['pivot'] = pivot!.toJson();
    }
    return data;
  }
}

class Pivot {
  int? workerId;
  int? notificationId;
  int? seen;

  Pivot({this.workerId, this.notificationId, this.seen});

  Pivot.fromJson(Map<String, dynamic> json) {
    workerId = json['worker_id'];
    notificationId = json['notification_id'];
    seen = json['seen'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['worker_id'] = workerId;
    data['notification_id'] = notificationId;
    data['seen'] = seen;
    return data;
  }
}
