/// A single GPS data point returned inside a GPSwox route history response.
class PlaybackRoutePoint {
  final double lat;
  final double lng;
  final double speed; // km/h
  final String time; // ISO 8601 or server-formatted string
  final double? altitude;
  final double? course;
  final bool valid;

  const PlaybackRoutePoint({
    required this.lat,
    required this.lng,
    required this.speed,
    required this.time,
    this.altitude,
    this.course,
    this.valid = true,
  });

  factory PlaybackRoutePoint.fromMap(Map<String, dynamic> map) {
    return PlaybackRoutePoint(
      lat: _toDouble(map['lat'] ?? map['latitude'] ?? 0),
      lng: _toDouble(map['lng'] ?? map['lon'] ?? map['longitude'] ?? 0),
      speed: _toDouble(map['speed'] ?? 0),
      time: (map['time'] ?? map['dt_server'] ?? map['timestamp'] ?? '').toString(),
      altitude: map['altitude'] != null ? _toDouble(map['altitude']) : null,
      course: map['course'] != null ? _toDouble(map['course']) : null,
      valid: map['valid'] == null ? true : (map['valid'] == 1 || map['valid'] == true),
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  @override
  String toString() =>
      'PlaybackRoutePoint(lat: $lat, lng: $lng, speed: $speed, time: $time, valid: $valid)';
}
