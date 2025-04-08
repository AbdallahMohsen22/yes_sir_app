import 'dart:io';

class CompanyModel {
  String? isCompany;
  String? name;
  String? email;
  String? mobile_number;
  String? password;
  String? cityId;
  String? latitude;
  String? longitude;
  String? activity;
  String? code_number;
  String? landline_number;
  String? owner;
  String? responsible_name;
  String? deviceToken;
  File? document_1;
  File? document_2;
  File? document_3;

  CompanyModel({
    this.isCompany,
    this.name,
    this.email,
    this.mobile_number,
    this.password,
    this.cityId,
    this.latitude,
    this.longitude,
    this.activity,
    this.code_number,
    this.landline_number,
    this.document_1,
    this.document_2,
    this.document_3,
    this.owner,
    this.responsible_name,
    this.deviceToken,
  });
}