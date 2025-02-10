class WorkerModel {
  String? id,name, email, deviceToken, password, phone,cityId,clientId,latitude,longitude;
  dynamic image;

  WorkerModel(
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
      "id_photo": image,
      "id_number": id,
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
