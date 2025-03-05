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
  dynamic displayOrder;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  List<Categories>? categories;
  List<Services>? services;

  Data({
    this.id,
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
  String? titleEn;
  String? titleAr;
  String? photo;
  int? active;
  int? tradeId;
  String? createdAt;
  String? updatedAt;
  List<Services>? services;

  Categories({
    this.id,
    this.titleEn,
    this.titleAr,
    this.photo,
    this.active,
    this.tradeId,
    this.createdAt,
    this.updatedAt,
    this.services,
  });

  Categories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    titleEn = json['title_en'];
    titleAr = json['title_ar'];
    photo = json['photo'];
    active = json['active'];
    tradeId = json['trade_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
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
    data['trade_id'] = tradeId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Services {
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
  int? price;

  Services({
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
    this.price,
  });

  Services.fromJson(Map<String, dynamic> json) {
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
    price = json['price'];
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
    data['price'] = price;
    return data;
  }
}