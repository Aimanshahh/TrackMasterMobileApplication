/// Represents the `device_data` object in the GPSWOX get_devices response.
///
/// Contains real-time GPS position, speed, engine status, and address data.
class DeviceDataModel {
  final int? id;
  final int? deviceId;
  final int? positionId;
  final double? lat;
  final double? lng;
  final double? altitude;
  final double? angle;
  final double? speed;
  final String? address;
  final String? deviceTime;
  final String? serverTime;
  final int? rawTime;
  final String? status;
  final String? ack;
  final int? satellites;
  final int? rssi;
  final double? power;
  final double? battery;
  final double? batteryPercentage;
  final String? ip;
  final int? gsm;
  final double? mileage;
  final String? vehicleType;

  /// 1 = engine ON, 0 = engine OFF, null = unknown.
  final int? engineStatus;

  const DeviceDataModel({
    this.id,
    this.deviceId,
    this.positionId,
    this.lat,
    this.lng,
    this.altitude,
    this.angle,
    this.speed,
    this.address,
    this.deviceTime,
    this.serverTime,
    this.rawTime,
    this.status,
    this.ack,
    this.satellites,
    this.rssi,
    this.power,
    this.battery,
    this.batteryPercentage,
    this.ip,
    this.gsm,
    this.mileage,
    this.vehicleType,
    this.engineStatus,
  });

  factory DeviceDataModel.fromMap(Map<String, dynamic> map) {
    return DeviceDataModel(
      id: _parseInt(map['id']),
      deviceId: _parseInt(map['device_id']),
      positionId: _parseInt(map['position_id']),
      lat: _parseDouble(map['lat']),
      lng: _parseDouble(map['lng']),
      altitude: _parseDouble(map['altitude']),
      angle: _parseDouble(map['angle']),
      speed: _parseDouble(map['speed']),
      address: map['address']?.toString(),
      deviceTime: map['device_time']?.toString(),
      serverTime: map['server_time']?.toString(),
      rawTime: _parseInt(map['raw_time']),
      status: map['status']?.toString(),
      ack: map['ack']?.toString(),
      satellites: _parseInt(map['satellites']),
      rssi: _parseInt(map['rssi']),
      power: _parseDouble(map['power']),
      battery: _parseDouble(map['battery']),
      batteryPercentage: _parseDouble(map['battery_percentage']),
      ip: map['ip']?.toString(),
      gsm: _parseInt(map['gsm']),
      mileage: _parseDouble(map['mileage']),
      vehicleType: map['vehicle_type']?.toString(),
      engineStatus: _parseInt(map['engine_status']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'device_id': deviceId,
      'position_id': positionId,
      'lat': lat,
      'lng': lng,
      'altitude': altitude,
      'angle': angle,
      'speed': speed,
      'address': address,
      'device_time': deviceTime,
      'server_time': serverTime,
      'raw_time': rawTime,
      'status': status,
      'ack': ack,
      'satellites': satellites,
      'rssi': rssi,
      'power': power,
      'battery': battery,
      'battery_percentage': batteryPercentage,
      'ip': ip,
      'gsm': gsm,
      'mileage': mileage,
      'vehicle_type': vehicleType,
      'engine_status': engineStatus,
    };
  }

  DeviceDataModel copyWith({
    int? id,
    int? deviceId,
    int? positionId,
    double? lat,
    double? lng,
    double? altitude,
    double? angle,
    double? speed,
    String? address,
    String? deviceTime,
    String? serverTime,
    int? rawTime,
    String? status,
    String? ack,
    int? satellites,
    int? rssi,
    double? power,
    double? battery,
    double? batteryPercentage,
    String? ip,
    int? gsm,
    double? mileage,
    String? vehicleType,
    int? engineStatus,
  }) {
    return DeviceDataModel(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      positionId: positionId ?? this.positionId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      altitude: altitude ?? this.altitude,
      angle: angle ?? this.angle,
      speed: speed ?? this.speed,
      address: address ?? this.address,
      deviceTime: deviceTime ?? this.deviceTime,
      serverTime: serverTime ?? this.serverTime,
      rawTime: rawTime ?? this.rawTime,
      status: status ?? this.status,
      ack: ack ?? this.ack,
      satellites: satellites ?? this.satellites,
      rssi: rssi ?? this.rssi,
      power: power ?? this.power,
      battery: battery ?? this.battery,
      batteryPercentage: batteryPercentage ?? this.batteryPercentage,
      ip: ip ?? this.ip,
      gsm: gsm ?? this.gsm,
      mileage: mileage ?? this.mileage,
      vehicleType: vehicleType ?? this.vehicleType,
      engineStatus: engineStatus ?? this.engineStatus,
    );
  }

  /// `true` if engine is reported as ON.
  bool get isEngineOn => engineStatus == 1;

  /// `true` if speed > 0.
  bool get isMoving => (speed ?? 0) > 0;

  static int? _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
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
