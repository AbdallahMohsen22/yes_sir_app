import 'dart:io';

class CompanyModel {
  String? name;
  String? activity;
  String? code_number;
  String? mobile_number;
  String? landline_number;
  String? owner;
  String? responsible_name;
  String? email;
  String? deviceToken;
  File? document_1;
  File? document_2;
  File? document_3;

  CompanyModel({
    this.name,
    this.activity,
    this.code_number,
    this.mobile_number,
    this.landline_number,
    this.document_1,
    this.document_2,
    this.document_3,
    this.owner,
    this.responsible_name,
    this.email,
    this.deviceToken,
  });
}