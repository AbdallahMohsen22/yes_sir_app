class UserModel {
  String? id,name, email, deviceToken, password, phone,cityId,clientId,latitude,longitude;
  dynamic image;

  UserModel(
      {this.id,
        this.image,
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
      "id_number":id,
      "id_photo": image,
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
