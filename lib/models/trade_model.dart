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