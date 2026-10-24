import 'package:track_master/models/playback/playback_route_point.dart';
import 'package:track_master/models/playback/playback_segment.dart';

class PlaybackSummary {
  final String totalDistance; // e.g. "4.0 km"
  final String moveDuration; // e.g. "21min 10s"
  final String stopDuration; // e.g. "12h 10min"
  final String avgSpeed; // e.g. "26 km/h"

  const PlaybackSummary({
    required this.totalDistance,
    required this.moveDuration,
    required this.stopDuration,
    required this.avgSpeed,
  });

  static const PlaybackSummary empty = PlaybackSummary(
    totalDistance: '0 km',
    moveDuration: '0s',
    stopDuration: '0s',
    avgSpeed: '0 km/h',
  );

  factory PlaybackSummary.fromSegments(List<PlaybackSegment> segments) {
    double totalKm = 0;
    int moveSeconds = 0;
    int stopSeconds = 0;

    for (final seg in segments) {
      totalKm += seg.distanceKm;
      if (seg.type == 'R') {
        moveSeconds += seg.durationSeconds;
      } else {
        stopSeconds += seg.durationSeconds;
      }
    }

    final double avgSpeed =
        moveSeconds > 0 ? (totalKm / (moveSeconds / 3600)) : 0;

    return PlaybackSummary(
      totalDistance: '${totalKm.toStringAsFixed(1)} km',
      moveDuration: _formatDuration(moveSeconds),
      stopDuration: _formatDuration(stopSeconds),
      avgSpeed: '${avgSpeed.round()} km/h',
    );
  }

  static String _formatDuration(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    if (h > 0) return '${h}h ${m}min';
    if (m > 0) return '${m}min ${s}s';
    return '${s}s';
  }
}

/// The full parsed response for a single day's playback history.
class PlaybackRouteData {
  final PlaybackSummary summary;
  final List<PlaybackRoutePoint> points;
  final List<PlaybackSegment> segments;

  const PlaybackRouteData({
    required this.summary,
    required this.points,
    required this.segments,
  });

  bool get isEmpty => points.isEmpty;

  static const PlaybackRouteData empty = PlaybackRouteData(
    summary: PlaybackSummary.empty,
    points: [],
    segments: [],
  );

  /// Parses the raw decoded JSON returned by
  /// `/api/get_history?...` into a usable [PlaybackRouteData].
  factory PlaybackRouteData.fromApiResponse(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List || rawItems.isEmpty) return PlaybackRouteData.empty;

    final allSegments = rawItems
        .whereType<Map<String, dynamic>>()
        .map(PlaybackSegment.fromMap)
        .toList();

    // Flatten every point (including markers) for drawing the polyline,
    // dropping GPS-invalid points.
    final allPoints = <PlaybackRoutePoint>[
      for (final seg in allSegments)
        for (final p in seg.points)
          if (p.valid) p,
    ];

    // Marker-only entries (single-point, no duration) aren't real
    // stop/drive segments — exclude them from the segments list shown in UI.
    final realSegments =
        allSegments.where((s) => !s.isMarkerOnly).toList();

    if (allPoints.isEmpty) return PlaybackRouteData.empty;

    return PlaybackRouteData(
      summary: PlaybackSummary.fromSegments(realSegments),
      points: allPoints,
      segments: realSegments,
    );
  }
}
