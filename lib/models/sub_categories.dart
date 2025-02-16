
class SubCategoriesModel {
  bool? status;
  int? code;
  String? msg;
  Data? data;

  SubCategoriesModel({this.status, this.code, this.msg, this.data});

  SubCategoriesModel.fromJson(Map<String, dynamic> json) {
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
  String? titleEn;
  String? titleAr;
  String? photo;
  int? active;
  int? displayOrder;
  String? createdAt;
  String? updatedAt;
  Null deletedAt;
  List<Categories>? categories;
  List<Services>? services;

  Data(
      {this.id,
      this.titleEn,
      this.titleAr,
      this.photo,
      this.active,
      this.displayOrder,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.categories,
        this.services,
      });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    titleEn = json['title_en'];
    titleAr = json['title_ar'];
    photo = json['photo'];
    active = json['active'];
    displayOrder = json['display_order'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    if (json['categories'] != null) {
      categories = <Categories>[];
      json['categories'].forEach((v) {
        categories!.add(Categories.fromJson(v));
      });
    }
    if (json['services'] != null) {
      services = <Services>[];
      json['services'].forEach((v) {
        services!.add(Services.fromJson(v));
      });
    }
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
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Categories {
  int? id;
  String? title_en;
  String? title_ar;
  String? photo;
  int? active;
  int? trade_id;
  List<Services>? services;

  Categories(
      {this.id, this.title_en,this.title_ar, this.photo, this.active, this.trade_id, this.services});

  Categories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title_en = json['title_en'];
    title_ar = json['title_ar'];
    photo = json['photo'];
    active = json['active'];
    trade_id = json['trade_id'];
    if (json['services'] != null) {
      services = <Services>[];
      json['services'].forEach((v) {
        services!.add(Services.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title_en'] = title_en;
    data['title_ar'] = title_ar;
    data['photo'] = photo;
    data['active'] = active;
    data['trade_id'] = trade_id;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Services {
  int? id;
  String? photo;
  String? title_en;
  String? title_ar;
  int? active;
  int? trade_id;
  int? category_id;
  List<Cities>? cities;

  Services(
      {this.id, this.title_en,this.title_ar, this.photo, this.active, this.trade_id,this.category_id,this.cities});

  Services.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title_en = json['title_en'];
    title_ar = json['title_ar'];
    photo = json['photo'];
    active = json['active'];
    trade_id = json['trade_id'];
    category_id = json['category_id'];
    if (json['cities'] != null) {
      cities = <Cities>[];
      json['cities'].forEach((v) {
        cities!.add(Cities.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title_en'] = title_en;
    data['title_ar'] = title_ar;
    data['photo'] = photo;
    data['active'] = active;
    data['trade_id'] = trade_id;
    data['category_id'] = category_id;
    if (cities != null) {
      data['cities'] = cities!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Cities {
  final int? id;
  //final String? title_en;
  final String? title_ar;
  final int? price;

  Cities({
    this.id,
    //this.title_en,
    this.title_ar,
    this.price,
  });

  // Factory constructor to create a CountryData from JSON
  factory Cities.fromJson(Map<String, dynamic> json) {
    return Cities(
      id: json['id'],
      //title_en: json['title_en'],
      title_ar: json['title_ar'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    //data['title_en'] = title_en;
    data['title_ar'] = title_ar;
    data['price'] = price;

    return data;
  }
}
