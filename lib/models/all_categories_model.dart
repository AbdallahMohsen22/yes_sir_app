class AllCategories {
  bool? status;
  int? code;
  String? msg;
  List<Data>? data;

  AllCategories({this.status, this.code, this.msg, this.data});

  AllCategories.fromJson(Map<String, dynamic> json) {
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
  String? title_en;
  String? title_ar;
  String? photo;


  Data({this.id, this.title_en,this.title_ar, this.photo});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title_en = json['title_en'];
    title_ar = json['title_ar'];
    photo = json['photo'];

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title_en'] = title_en;
    data['title_ar'] = title_ar;
    data['photo'] = photo;

    return data;
  }
}
