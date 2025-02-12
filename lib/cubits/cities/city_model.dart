class CityData {
  final int? id;
  final String? title_en;
  final String? title_ar;
  final String? currency;

  CityData({
    this.id,
    this.title_en,
    this.title_ar,
    this.currency,
  });

  // Factory constructor to create a CountryData from JSON
  factory CityData.fromJson(Map<String, dynamic> json) {
    return CityData(
      id: json['id'],
      title_en: json['title_en'],
      title_ar: json['title_ar'],
      currency: json['currency'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title_en'] = title_en;
    data['title_ar'] = title_ar;
    data['currency'] = currency;

    return data;
  }
}