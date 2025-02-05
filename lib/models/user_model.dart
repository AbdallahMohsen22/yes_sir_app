class UserModel {
  String? name, email, deviceToken, password, phone,cityId,clientId,latitude,longitude;
  dynamic image;

  UserModel(
      {this.image,
      this.name,
      this.password,
      this.email,
      this.phone,
      this.cityId,
      this.clientId,
      this.latitude,
      this.longitude,
      this.deviceToken,});

  Map<String, dynamic> toJson() {
    return {
      "image": image,
      "name": name,
      "password": password,
      "email": email,
      "phone": phone,
      "device_token": deviceToken,
      "city_id": cityId,
      "client_id": clientId,
      "latitude": latitude,
      "longitude": longitude
    };
  }
}
