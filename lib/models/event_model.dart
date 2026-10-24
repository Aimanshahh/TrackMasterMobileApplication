/// Represents a notification event returned by the `/get_events` API endpoint.
class EventModel {
  final int id;
  final int? userId;
  final int? deviceId;
  final int? geofenceId;
  final int? poiId;
  final int? positionId;
  final int? alertId;
  final String? type;
  final String? message;
  final String? address;
  final double? altitude;
  final double? course;
  final double? latitude;
  final double? longitude;
  final String? power;
  final double? speed;
  final String? time;
  final int? deleted;
  final String? createdAt;
  final String? updatedAt;
  final Map<String, dynamic>? additional;
  final String? eventHash;
  final String? name;
  final String? detail;
  final String? geofence;
  final String? deviceName;

  const EventModel({
    required this.id,
    this.userId,
    this.deviceId,
    this.geofenceId,
    this.poiId,
    this.positionId,
    this.alertId,
    this.type,
    this.message,
    this.address,
    this.altitude,
    this.course,
    this.latitude,
    this.longitude,
    this.power,
    this.speed,
    this.time,
    this.deleted,
    this.createdAt,
    this.updatedAt,
    this.additional,
    this.eventHash,
    this.name,
    this.detail,
    this.geofence,
    this.deviceName,
  });

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: _parseInt(map['id']) ?? 0,
      userId: _parseInt(map['user_id']),
      deviceId: _parseInt(map['device_id']),
      geofenceId: _parseInt(map['geofence_id']),
      poiId: _parseInt(map['poi_id']),
      positionId: _parseInt(map['position_id']),
      alertId: _parseInt(map['alert_id']),
      type: map['type']?.toString(),
      message: map['message']?.toString(),
      address: map['address']?.toString(),
      altitude: _parseDouble(map['altitude']),
      course: _parseDouble(map['course']),
      latitude: _parseDouble(map['latitude']),
      longitude: _parseDouble(map['longitude']),
      power: map['power']?.toString(),
      speed: _parseDouble(map['speed']),
      time: map['time']?.toString(),
      deleted: _parseInt(map['deleted']),
      createdAt: map['created_at']?.toString(),
      updatedAt: map['updated_at']?.toString(),
      additional: map['additional'] is Map ? Map<String, dynamic>.from(map['additional'] as Map) : null,
      eventHash: map['event_hash']?.toString(),
      name: map['name']?.toString(),
      detail: map['detail']?.toString(),
      geofence: map['geofence']?.toString(),
      deviceName: map['device_name']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'device_id': deviceId,
      'geofence_id': geofenceId,
      'poi_id': poiId,
      'position_id': positionId,
      'alert_id': alertId,
      'type': type,
      'message': message,
      'address': address,
      'altitude': altitude,
      'course': course,
      'latitude': latitude,
      'longitude': longitude,
      'power': power,
      'speed': speed,
      'time': time,
      'deleted': deleted,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'additional': additional,
      'event_hash': eventHash,
      'name': name,
      'detail': detail,
      'geofence': geofence,
      'device_name': deviceName,
    };
  }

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
