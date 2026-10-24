import 'package:google_maps_flutter/google_maps_flutter.dart';

class PlaybackMapFrame {
  final LatLng? position;
  final double bearing;

  const PlaybackMapFrame({
    required this.position,
    required this.bearing,
  });

  static const PlaybackMapFrame empty = PlaybackMapFrame(
    position: null,
    bearing: 0.0,
  );

  factory PlaybackMapFrame.fromMap(Map<String, dynamic> map) {
    final double? lat = (map['lat'] as num?)?.toDouble();
    final double? lng = (map['lng'] as num?)?.toDouble();
    return PlaybackMapFrame(
      position: lat == null || lng == null ? null : LatLng(lat, lng),
      bearing: (map['bearing'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lat': position?.latitude,
      'lng': position?.longitude,
      'bearing': bearing,
    };
  }
}
