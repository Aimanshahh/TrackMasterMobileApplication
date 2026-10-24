import 'package:track_master/models/devices/pivot_model.dart';

/// Represents a single entry in the `services` array of a GPSWOX device.
class DeviceServiceModel {
  final int? id;
  final int? deviceId;
  final String? name;
  final int? expirationByMileage;
  final double? intervalMileage;
  final double? lastServiceMileage;
  final int? expirationByDays;
  final int? intervalDays;
  final String? lastServiceDate;
  final int? expirationByEngineHours;
  final double? intervalEngineHours;
  final double? lastServiceEngineHours;
  final String? reminderType;
  final String? emailList;
  final String? description;
  final double? expiredMileage;
  final int? expiredDays;
  final double? expiredEngineHours;
  final PivotModel? pivot;

  const DeviceServiceModel({
    this.id,
    this.deviceId,
    this.name,
    this.expirationByMileage,
    this.intervalMileage,
    this.lastServiceMileage,
    this.expirationByDays,
    this.intervalDays,
    this.lastServiceDate,
    this.expirationByEngineHours,
    this.intervalEngineHours,
    this.lastServiceEngineHours,
    this.reminderType,
    this.emailList,
    this.description,
    this.expiredMileage,
    this.expiredDays,
    this.expiredEngineHours,
    this.pivot,
  });

  factory DeviceServiceModel.fromMap(Map<String, dynamic> map) {
    return DeviceServiceModel(
      id: _parseInt(map['id']),
      deviceId: _parseInt(map['device_id']),
      name: map['name']?.toString(),
      expirationByMileage: _parseInt(map['expiration_by_mileage']),
      intervalMileage: _parseDouble(map['interval_mileage']),
      lastServiceMileage: _parseDouble(map['last_service_mileage']),
      expirationByDays: _parseInt(map['expiration_by_days']),
      intervalDays: _parseInt(map['interval_days']),
      lastServiceDate: map['last_service_date']?.toString(),
      expirationByEngineHours: _parseInt(map['expiration_by_engine_hours']),
      intervalEngineHours: _parseDouble(map['interval_engine_hours']),
      lastServiceEngineHours: _parseDouble(map['last_service_engine_hours']),
      reminderType: map['reminder_type']?.toString(),
      emailList: map['email_list']?.toString(),
      description: map['description']?.toString(),
      expiredMileage: _parseDouble(map['expired_mileage']),
      expiredDays: _parseInt(map['expired_days']),
      expiredEngineHours: _parseDouble(map['expired_engine_hours']),
      pivot: map['pivot'] is Map
          ? PivotModel.fromMap(
              (map['pivot'] as Map).cast<String, dynamic>(),
            )
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'device_id': deviceId,
      'name': name,
      'expiration_by_mileage': expirationByMileage,
      'interval_mileage': intervalMileage,
      'last_service_mileage': lastServiceMileage,
      'expiration_by_days': expirationByDays,
      'interval_days': intervalDays,
      'last_service_date': lastServiceDate,
      'expiration_by_engine_hours': expirationByEngineHours,
      'interval_engine_hours': intervalEngineHours,
      'last_service_engine_hours': lastServiceEngineHours,
      'reminder_type': reminderType,
      'email_list': emailList,
      'description': description,
      'expired_mileage': expiredMileage,
      'expired_days': expiredDays,
      'expired_engine_hours': expiredEngineHours,
      'pivot': pivot?.toMap(),
    };
  }

  DeviceServiceModel copyWith({
    int? id,
    int? deviceId,
    String? name,
    int? expirationByMileage,
    double? intervalMileage,
    double? lastServiceMileage,
    int? expirationByDays,
    int? intervalDays,
    String? lastServiceDate,
    int? expirationByEngineHours,
    double? intervalEngineHours,
    double? lastServiceEngineHours,
    String? reminderType,
    String? emailList,
    String? description,
    double? expiredMileage,
    int? expiredDays,
    double? expiredEngineHours,
    PivotModel? pivot,
  }) {
    return DeviceServiceModel(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      expirationByMileage: expirationByMileage ?? this.expirationByMileage,
      intervalMileage: intervalMileage ?? this.intervalMileage,
      lastServiceMileage: lastServiceMileage ?? this.lastServiceMileage,
      expirationByDays: expirationByDays ?? this.expirationByDays,
      intervalDays: intervalDays ?? this.intervalDays,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      expirationByEngineHours:
          expirationByEngineHours ?? this.expirationByEngineHours,
      intervalEngineHours: intervalEngineHours ?? this.intervalEngineHours,
      lastServiceEngineHours:
          lastServiceEngineHours ?? this.lastServiceEngineHours,
      reminderType: reminderType ?? this.reminderType,
      emailList: emailList ?? this.emailList,
      description: description ?? this.description,
      expiredMileage: expiredMileage ?? this.expiredMileage,
      expiredDays: expiredDays ?? this.expiredDays,
      expiredEngineHours: expiredEngineHours ?? this.expiredEngineHours,
      pivot: pivot ?? this.pivot,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _parseDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
