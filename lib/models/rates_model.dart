// models/rate_model.dart
class Rate {
  final int id;
  final int rate;
  final String? description;
  final int raterId;
  final String raterType;
  final Rater rater;

  Rate({
    required this.id,
    required this.rate,
    this.description,
    required this.raterId,
    required this.raterType,
    required this.rater,
  });

  factory Rate.fromJson(Map<String, dynamic> json) {
    return Rate(
      id: json['id'],
      rate: json['rate'],
      description: json['description'],
      raterId: json['rater_id'],
      raterType: json['rater_type'],
      rater: Rater.fromJson(json['rater']),
    );
  }
}

class Rater {
  final int id;
  final String name;

  Rater({required this.id, required this.name});

  factory Rater.fromJson(Map<String, dynamic> json) {
    return Rater(
      id: json['id'] is String ? int.tryParse(json['id']) ?? 0 : json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
    );
  }
}

class RatesResponse {
  final List<Rate> rates;
  final int currentPage;
  final int lastPage;
  final String? nextPageUrl;

  RatesResponse({
    required this.rates,
    required this.currentPage,
    required this.lastPage,
    this.nextPageUrl,
  });

  factory RatesResponse.fromJson(Map<String, dynamic> json) {
    // Safely parse integer values
    final currentPage = json['current_page'] is String
        ? int.tryParse(json['current_page']) ?? 1
        : json['current_page'] as int? ?? 1;

    final lastPage = json['last_page'] is String
        ? int.tryParse(json['last_page']) ?? 1
        : json['last_page'] as int? ?? 1;

    // Safely parse the rates list
    List<Rate> rates = [];
    if (json['data'] is List) {
      rates = (json['data'] as List).map((i) {
        try {
          return Rate.fromJson(i);
        } catch (e) {
          print('Error parsing rate item: $e');
          return Rate(
            id: 0,
            rate: 0,
            raterId: 0,
            raterType: 'unknown',
            rater: Rater(id: 0, name: 'Unknown'),
          );
        }
      }).toList();
    }

    return RatesResponse(
      rates: rates,
      currentPage: currentPage,
      lastPage: lastPage,
      nextPageUrl: json['next_page_url'],
    );
  }
}