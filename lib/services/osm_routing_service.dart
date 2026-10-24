import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;

/// Result of an OSRM route request, shaped to match what
/// LocationProvider already expects from the Google Directions flow
/// (polyline points + distance/duration text + error).
class OsmRouteResult {
  const OsmRouteResult({
    this.points = const [],
    this.distanceText,
    this.durationText,
    this.error,
  });

  final List<LatLng> points;
  final String? distanceText;
  final String? durationText;
  final String? error;

  bool get hasError => error != null;
}

/// Handles OSM-based routing (via OSRM) completely separately from
/// LocationProvider, per the "keep the provider from becoming
/// unnecessarily complicated" requirement. LocationProvider only calls
/// [getRoute] and copies the result into its existing route fields.
///
/// NOTE: the default base URL points at OSRM's public demo server
/// (router.project-osrm.org). That server is rate-limited and explicitly
/// NOT intended for production traffic — swap [baseUrl] for a
/// self-hosted OSRM instance before shipping this to real users.
class OsmRoutingService {
  OsmRoutingService._();
  static final OsmRoutingService instance = OsmRoutingService._();

  /// Public OSRM demo server, "driving" profile. Replace with your own
  /// OSRM deployment's URL (e.g. https://osrm.yourdomain.com/route/v1/driving)
  /// when one is available.
  String baseUrl = 'https://router.project-osrm.org/route/v1/driving';

  final Dio _dio = Dio();

  Future<OsmRouteResult> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    // OSRM expects "lng,lat" pairs, the opposite order of LatLng(lat, lng).
    final String coordinates =
        '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}';

    try {
      final response = await _dio.get(
        '$baseUrl/$coordinates',
        queryParameters: {
          'overview': 'full',
          'geometries': 'geojson',
          'alternatives': 'false',
          'steps': 'false',
        },
      );

      final dynamic data = response.data;
      final String code =
          data is Map ? (data['code']?.toString() ?? 'UnknownError') : 'InvalidResponse';

      if (code != 'Ok') {
        final String message = data is Map
            ? (data['message']?.toString() ?? code)
            : 'Invalid response from OSRM.';
        return OsmRouteResult(error: 'OSRM routing error: $message');
      }

      final List routes = data['routes'] as List? ?? const [];
      if (routes.isEmpty) {
        return const OsmRouteResult(
          error: 'OSRM returned Ok but no route was found.',
        );
      }

      final route = routes.first;
      final Map<String, dynamic>? geometry =
          route['geometry'] as Map<String, dynamic>?;
      final List? coords = geometry?['coordinates'] as List?;

      final List<LatLng> points = (coords ?? const [])
          .map<LatLng>((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
          .toList();

      final double? distanceMeters = (route['distance'] as num?)?.toDouble();
      final double? durationSeconds = (route['duration'] as num?)?.toDouble();

      return OsmRouteResult(
        points: points,
        distanceText: distanceMeters != null ? _formatDistance(distanceMeters) : null,
        durationText: durationSeconds != null ? _formatDuration(durationSeconds) : null,
      );
    } on DioException catch (e) {
      final String message = 'OSRM request failed: ${e.message ?? e.toString()}';
      log(message);
      return OsmRouteResult(error: message);
    } catch (e) {
      final String message = 'Error fetching OSRM route: $e';
      log(message);
      return OsmRouteResult(error: message);
    }
  }

  String _formatDistance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
    return '${meters.round()} m';
  }

  String _formatDuration(double seconds) {
    final int totalMinutes = (seconds / 60).round();
    if (totalMinutes >= 60) {
      final int hours = totalMinutes ~/ 60;
      final int minutes = totalMinutes % 60;
      return minutes > 0 ? '$hours hr $minutes min' : '$hours hr';
    }
    return '$totalMinutes min';
  }
}