class UserModel {
  String? id,name, email, deviceToken, password, phone,cityId,countryId,clientId,tradeId,idNumber,latitude,longitude;
  dynamic image;

  UserModel(
      {this.id,
        this.image,
      this.name,
      this.password,
      this.email,
      this.phone,
      this.cityId,
      this.tradeId,
      this.idNumber,
      this.clientId,
      this.countryId,
      this.latitude,
      this.longitude,
      this.deviceToken,});

  Map<String, dynamic> toJson() {
    return {
      "id_number":idNumber,
      "id_photo": image,
      "name": name,
      "password": password,
      "email": email,
      "phone": phone,
      "device_token": deviceToken,
      "city_id": countryId,
      "country_id": cityId,
      "trade_id": tradeId,
      "client_id": clientId,
      "latitude": latitude,
      "longitude": longitude
    };
  }
}
