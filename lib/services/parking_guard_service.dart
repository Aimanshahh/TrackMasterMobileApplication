import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';

/// Network layer for the Instant Parking Guard (Instant Geofence Circle) system.
///
/// Responsibilities — pure data transport only:
///   1. [activateParkingGuard]  → POST /add_geofence
///   2. [_lookupGeofenceId]     → GET  /get_geofences  (internal lookup step)
///   3. [deactivateParkingGuard]→ GET  /get_geofences  + POST /destroy_geofence
///
/// Rules:
///   - Uses [ApiService] exclusively — never imports Dio directly.
///   - Reads [user_api_hash] from [SharedPreferenceService] — never hardcodes.
///   - Returns typed primitives / booleans — never raw Maps to callers.
///   - Zero business logic, zero UI logic, zero state management.
///   - All errors are wrapped into [AppException] and re-thrown.
class ParkingGuardService {
  ParkingGuardService._();

  static final ParkingGuardService instance = ParkingGuardService._();

  static const String _tag = 'ParkingGuardService';

  // ─── Geofence name convention ────────────────────────────────────────────────

  /// Constructs the canonical geofence name used for lookup/destroy.
  static String geofenceName(int deviceId) => 'Parking_Lock_$deviceId';

  /// Name prefix that tags every Parking Guard zone.
  static const String geofenceNamePrefix = 'Parking_Lock_';

  // ─── Activate ────────────────────────────────────────────────────────────────

  /// Creates a 100-metre circular geofence centred on [latitude]/[longitude]
  /// for the given [deviceId].
  ///
  /// Returns `true` if the server acknowledges with `{"status": 1}`.
  /// Throws [AppException] on network failure or unexpected server response.
  Future<bool> activateParkingGuard({
    required int deviceId,
    required double latitude,
    required double longitude,
  }) async {
    final String hash = _requireHash();

    AppLogger.d('[$_tag] activateParkingGuard — device=$deviceId '
        'lat=$latitude lng=$longitude');

    final Map<String, dynamic> body = <String, dynamic>{
      'user_api_hash': hash,
      'name': geofenceName(deviceId),
      'type': 'circle',
      'polygon': '',
      'center': '{"lat":$latitude,"lng":$longitude}',
      'radius': 100,
      'device_id': deviceId,
      'polygon_color': '#FF0000',
    };

    final Map<String, dynamic> response = await ApiService.instance.post(
      ApiConstants.addGeofence,
      data: body,
    );

    AppLogger.d('[$_tag] activateParkingGuard response=$response');

    final dynamic status = response['status'];
    final bool success = (status is int && status == 1) ||
        (status is String && status == '1') ||
        status == true;

    if (!success) {
      throw AppException(
        'Parking Guard activation failed — server returned status: $status',
      );
    }

    return true;
  }

  // ─── Deactivate (2-step lookup + destroy) ─────────────────────────────────

  /// Deactivates the Parking Guard for [deviceId].
  ///
  /// Step A — GET /get_geofences and scan the list for the canonical name.
  /// Step B — POST /destroy_geofence with the resolved ID.
  ///
  /// If the geofence is not found on the server (e.g. it was deleted
  /// externally, expired, or an earlier activation failed silently), this
  /// is treated as "already deactivated" rather than an error — there's
  /// nothing left to destroy, so the caller's local state should still be
  /// cleared cleanly instead of getting stuck in a permanent error loop.
  ///
  /// Returns `true` on success (including the "nothing to deactivate" case).
  /// Throws [AppException] only if the destroy call itself fails.
  Future<bool> deactivateParkingGuard({required int deviceId}) async {
    final String hash = _requireHash();

    AppLogger.d('[$_tag] deactivateParkingGuard — device=$deviceId');

    // ── Step A: lookup ────────────────────────────────────────────────────────
    // ── Step A: find every parking zone of this vehicle ───────────────────
    final List<int> geofenceIds = await _lookupGeofenceIds(
      hash: hash,
      deviceId: deviceId,
    );

    if (geofenceIds.isEmpty) {
      AppLogger.d(
        '[$_tag] No geofence found on server for device=$deviceId — '
        'treating as already deactivated.',
      );
      return true;
    }

    AppLogger.d(
      '[$_tag] resolved geofenceIds=$geofenceIds for device=$deviceId',
    );

    // ── Step B: destroy every matching zone (idempotent) ──────────────────
    for (final int geofenceId in geofenceIds) {
      final Map<String, dynamic> body = <String, dynamic>{
        'user_api_hash': hash,
        'geofence_id': geofenceId,
      };

      final Map<String, dynamic> response = await ApiService.instance.post(
        ApiConstants.destroyGeofence,
        data: body,
      );

      AppLogger.d('[$_tag] destroyGeofence($geofenceId) response=$response');

      final dynamic status = response['status'];
      final bool success = (status is int && status == 1) ||
          (status is String && status == '1') ||
          status == true;

      if (!success) {
        throw AppException(
          'Parking Guard deactivation failed — destroy returned status: $status',
        );
      }
    }

    return true;
  }

  // ─── Internal helpers ─────────────────────────────────────────────────────

  /// Fetches the full geofence list and resolves every integer id that
  /// belongs to the Parking Guard of [deviceId]: the canonical name
  /// (`Parking_Lock_<deviceId>`) or the tagged prefix + device_id. Duplicate
  /// and legacy zones of the same vehicle are all returned, and no other
  /// geofence is ever touched.
  Future<List<int>> _lookupGeofenceIds({
    required String hash,
    required int deviceId,
  }) async {
    final String targetName = geofenceName(deviceId);

    final dynamic raw = await ApiService.instance.getRaw(
      ApiConstants.getGeofences,
      queryParameters: <String, dynamic>{'user_api_hash': hash},
    );

    AppLogger.d('[$_tag] _lookupGeofenceIds raw=$raw');

    final List<int> ids = <int>[];

    void collect(dynamic list) {
      if (list is! List) return;
      for (final dynamic item in list) {
        if (item is! Map) continue;
        final String name = item['name']?.toString() ?? '';
        final bool nameMatch = name == targetName;
        final bool deviceMatch = name.startsWith(geofenceNamePrefix) &&
            _toInt(item['device_id']) == deviceId;
        if (!nameMatch && !deviceMatch) continue;
        final int? id = _toInt(item['id']);
        if (id != null && !ids.contains(id)) ids.add(id);
      }
    }

    if (raw is List) {
      collect(raw);
    } else if (raw is Map) {
      // GPSWOX wraps the list: {items: {geofences: [...]}}.
      dynamic inner = raw['geofences'] ??
          raw['data'] ??
          raw['result'] ??
          raw['items'] ??
          raw;
      if (inner is Map) {
        inner = inner['geofences'] ??
            inner['data'] ??
            inner['result'] ??
            inner['items'] ??
            inner;
      }
      collect(inner);
    }

    return ids;
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }


  String _requireHash() {
    final String? hash = SharedPreferenceService.instance.getApiHash();
    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }
    return hash;
  }
}