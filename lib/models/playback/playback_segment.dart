import 'package:track_master/models/playback/playback_route_point.dart';

/// A parsed route segment from the GPSwox get_history response.
/// "R" = moving/route segment, "P" = stop/parking segment.
class PlaybackSegment {
  final String type; // "P" or "R"
  final int status; // raw status from API (1, 2, 3...)
  final String startTime;
  final String endTime;
  final String duration; // e.g. "3min 20s"
  final int durationSeconds;
  final double distanceKm;
  final double averageSpeed;
  final double topSpeed;
  final List<PlaybackRoutePoint> points;
  final String address;

  const PlaybackSegment({
    required this.type,
    required this.status,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.durationSeconds,
    required this.distanceKm,
    required this.averageSpeed,
    required this.topSpeed,
    required this.points,
    required this.address,
  });

  /// true when this entry is just a single-point marker (no real duration),
  /// e.g. the anchor point GPSwox sends before the requested range.
  bool get isMarkerOnly => duration.isEmpty && points.length <= 1;

  /// Backwards compatibility getters for timeline cards
  String get distance => '${distanceKm.toStringAsFixed(2)} km';
  String get avgSpeed => '${averageSpeed.toStringAsFixed(0)} km/h';

  factory PlaybackSegment.fromMap(Map<String, dynamic> map) {
    final int status = int.tryParse(map['status']?.toString() ?? '') ?? 0;

    // status 1 = moving/route, anything else (2 = idle/stop, 3 = marker) = "P"
    final String type = status == 1 ? 'R' : 'P';

    final List<dynamic> rawItems = (map['items'] as List<dynamic>?) ?? [];
    final points = rawItems
        .whereType<Map<String, dynamic>>()
        .map(PlaybackRoutePoint.fromMap)
        .toList();

    return PlaybackSegment(
      type: type,
      status: status,
      startTime: _s(map['show']),
      endTime: _s(map['left']),
      duration: _s(map['time']),
      durationSeconds: _toInt(map['time_seconds']),
      distanceKm: _toDouble(map['distance']),
      averageSpeed: _toDouble(map['average_speed'] ?? map['avg_speed']),
      topSpeed: _toDouble(map['top_speed']),
      points: points,
      address: _s(map['start_address'] ?? map['address'] ?? ''),
    );
  }

  static String _s(dynamic v) => v?.toString() ?? '';

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }
}
