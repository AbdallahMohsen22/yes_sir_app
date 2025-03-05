// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'one_service_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ServiceModelAdapter extends TypeAdapter<ServiceModel> {
  @override
  final int typeId = 0;

  @override
  ServiceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ServiceModel(
      status: fields[0] as bool?,
      code: fields[1] as int?,
      msg: fields[2] as String?,
      data: fields[3] as ServiceData?,
    );
  }

  @override
  void write(BinaryWriter writer, ServiceModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.status)
      ..writeByte(1)
      ..write(obj.code)
      ..writeByte(2)
      ..write(obj.msg)
      ..writeByte(3)
      ..write(obj.data);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ServiceDataAdapter extends TypeAdapter<ServiceData> {
  @override
  final int typeId = 1;

  @override
  ServiceData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ServiceData(
      id: fields[0] as int?,
      photo: fields[1] as String?,
      titleEn: fields[2] as String?,
      titleAr: fields[3] as String?,
      active: fields[4] as int?,
      tradeId: fields[5] as int?,
      categoryId: fields[6] as int?,
      createdAt: fields[7] as String?,
      updatedAt: fields[8] as String?,
      cities: (fields[9] as List?)?.cast<City>(),
      quantity: fields[10] as int?,
      description_en: fields[11] as String?,
      description_ar: fields[12] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ServiceData obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.photo)
      ..writeByte(2)
      ..write(obj.titleEn)
      ..writeByte(3)
      ..write(obj.titleAr)
      ..writeByte(4)
      ..write(obj.active)
      ..writeByte(5)
      ..write(obj.tradeId)
      ..writeByte(6)
      ..write(obj.categoryId)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.cities)
      ..writeByte(10)
      ..write(obj.quantity)
      ..writeByte(11)
      ..write(obj.description_en)
      ..writeByte(12)
      ..write(obj.description_ar);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CityAdapter extends TypeAdapter<City> {
  @override
  final int typeId = 2;

  @override
  City read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return City(
      id: fields[0] as int?,
      titleEn: fields[1] as String?,
      titleAr: fields[2] as String?,
      countryId: fields[3] as int?,
      createdAt: fields[4] as String?,
      updatedAt: fields[5] as String?,
      pivot: fields[6] as Pivot?,
    );
  }

  @override
  void write(BinaryWriter writer, City obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.titleEn)
      ..writeByte(2)
      ..write(obj.titleAr)
      ..writeByte(3)
      ..write(obj.countryId)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.pivot);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PivotAdapter extends TypeAdapter<Pivot> {
  @override
  final int typeId = 3;

  @override
  Pivot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Pivot(
      serviceId: fields[0] as int?,
      cityId: fields[1] as int?,
      price: fields[2] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Pivot obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.serviceId)
      ..writeByte(1)
      ..write(obj.cityId)
      ..writeByte(2)
      ..write(obj.price);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PivotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
