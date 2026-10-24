import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/background_service_manager.dart';
import 'package:track_master/services/parking_guard_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';

/// One guarded vehicle, decoded from the persisted per-vehicle store.
class ParkingGuardZone {
  const ParkingGuardZone({
    required this.deviceId,
    required this.lat,
    required this.lng,
    required this.radius,
    required this.name,
    required this.breached,
    required this.awaitingDecision,
  });

  final int deviceId;
  final double lat;
  final double lng;
  final double radius;
  final String name;
  final bool breached;
  final bool awaitingDecision;
}

/// Provider for the Instant Parking Guard feature (per vehicle).
///
/// - Creates a 100 meter geofence around every guarded vehicle.
/// - Draws each zone as a Google Maps Circle.
/// - The background isolate detects a zone exit (two consecutive readings)
///   and raises the notification alarm; THIS provider also detects the exit
///   from live positions and re-reads the shared store every few seconds, so
///   the decision dialog and in-app buzzer work even if the background
///   isolate is failing.
class ParkingGuardProvider extends ChangeNotifier {
  static const double parkingGuardRadiusMeters = 100.0;

  /// How often the persisted store is re-read from disk (the background
  /// isolate writes to it from another isolate).
  static const Duration _storeReloadInterval = Duration(seconds: 3);

  // Legacy single-vehicle keys (migrated once into the store, then removed).
  static const String parkingGuardActiveKey = 'parking_guard_active';
  static const String parkingGuardDeviceIdKey = 'parking_guard_device_id';
  static const String parkingGuardLatKey = 'parking_guard_lat';
  static const String parkingGuardLngKey = 'parking_guard_lng';
  static const String parkingGuardVehicleNameKey =
      'parking_guard_vehicle_name';
  static const String parkingGuardBreachedKey = 'parking_guard_breached';

  final AudioPlayer _alarmPlayer = AudioPlayer();
  static const String _alarmAsset = 'sounds/parking_breach.mp3';
  bool _isAlarmPlaying = false;
  bool _isProcessingLock = false;
  bool _liveCheckBusy = false;
  Timer? _reloadTimer;

  bool get isProcessingLock => _isProcessingLock;

  /// Raw decoded store:
  /// {zones: {deviceId: {...}}, pendingDelete: {deviceId: timestamp}}
  Map<String, dynamic> _store =
      SharedPreferenceService.decodeParkingGuardStore(null);
  String _storeSignature = '';

  Map<String, dynamic> get _zones => _store['zones'] as Map<String, dynamic>;
  Map<String, dynamic> get _pendingDelete =>
      _store['pendingDelete'] as Map<String, dynamic>;

  List<ParkingGuardZone> get _allZones {
    final List<ParkingGuardZone> out = <ParkingGuardZone>[];
    _zones.forEach((key, value) {
      final int? id = int.tryParse(key);
      if (id == null || value is! Map) return;
      out.add(ParkingGuardZone(
        deviceId: id,
        lat: _toDouble(value['lat']) ?? 0.0,
        lng: _toDouble(value['lng']) ?? 0.0,
        radius: _toDouble(value['radius']) ?? parkingGuardRadiusMeters,
        name: value['name']?.toString() ?? 'Your vehicle',
        breached: value['breached'] == true,
        awaitingDecision: value['awaitingDecision'] == true,
      ));
    });
    return out;
  }

  /// True while any vehicle has an active parking zone.
  bool get isParkingLockActive => _zones.isNotEmpty;

  /// True when [deviceId] itself is guarded.
  bool isGuarded(int? deviceId) =>
      deviceId != null && _zones.containsKey(deviceId.toString());

  /// First guarded device (kept for API compatibility; the UI is per vehicle).
  int? get activeDeviceId {
    final List<ParkingGuardZone> zones = _allZones;
    return zones.isEmpty ? null : zones.first.deviceId;
  }

  /// First guarded zone center (kept for API compatibility).
  LatLng? get activeCenter {
    final List<ParkingGuardZone> zones = _allZones;
    return zones.isEmpty ? null : LatLng(zones.first.lat, zones.first.lng);
  }

  /// Vehicles whose zone was exited and that still await the user's decision.
  List<ParkingGuardZone> get awaitingDecisionZones =>
      _allZones.where((zone) => zone.awaitingDecision).toList();

  /// True while any guarded vehicle awaits the user's decision.
  bool get isBreached => awaitingDecisionZones.isNotEmpty;

  /// Name of the first vehicle awaiting a decision (API compatibility).
  String? get breachedVehicleName =>
      awaitingDecisionZones.isEmpty ? null : awaitingDecisionZones.first.name;

  /// Every active parking zone, one Circle per guarded vehicle.
  Set<Circle> get parkingGuardCircles {
    final Set<Circle> circles = <Circle>{};
    for (final ParkingGuardZone zone in _allZones) {
      if (zone.lat == 0.0 && zone.lng == 0.0) continue;
      circles.add(Circle(
        circleId: CircleId('parking_guard_circle_${zone.deviceId}'),
        center: LatLng(zone.lat, zone.lng),
        radius: zone.radius,
        fillColor: Colors.blue.withAlpha(35),
        strokeColor: Colors.blue.withAlpha(210),
        strokeWidth: 3,
        visible: true,
      ));
    }
    return circles;
  }

  // ========================================================================
  // CONSTRUCTOR
  // ========================================================================

  ParkingGuardProvider() {
    _initializeAlarm();

    // allowAlarmStart: true so a breach that happened while the app was
    // closed also starts the in-app buzzer when the app opens.
    unawaited(_reloadStore(notify: true, allowAlarmStart: true));

    // The background isolate writes the breach from another isolate, so the
    // store must be re-read regularly or the dialog never appears.
    _reloadTimer = Timer.periodic(
      _storeReloadInterval,
      (_) => unawaited(_reloadStore()),
    );
  }

  Future<void> _initializeAlarm() async {
    try {
      await _alarmPlayer.setReleaseMode(ReleaseMode.loop);
      await _alarmPlayer.setVolume(1.0);

      await _alarmPlayer.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: true,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.alarm,
            audioFocus: AndroidAudioFocus.gainTransient,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {
              AVAudioSessionOptions.mixWithOthers,
              AVAudioSessionOptions.duckOthers,
            },
          ),
        ),
      );

      AppLogger.i('[ParkingGuardProvider] Buzzer initialized successfully.');
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] Buzzer initialization error: $e');
    }
  }

  // ========================================================================
  // STORE (per-vehicle state shared with the background isolate)
  // ========================================================================

  Future<void> _reloadStore({
    bool notify = true,
    bool allowAlarmStart = true,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      await _migrateLegacyKeys(prefs);

      final String? json =
          prefs.getString(SharedPreferenceService.keyParkingGuardZones);

      final Map<String, dynamic> decoded =
          SharedPreferenceService.decodeParkingGuardStore(json);

      final String signature =
          SharedPreferenceService.encodeParkingGuardStore(decoded);

      if (signature == _storeSignature) return;

      _store = decoded;
      _storeSignature = signature;

      _syncBuzzer(allowStart: allowAlarmStart);

      if (notify) notifyListeners();
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] Failed to reload store: $e');
    }
  }

  Future<void> _persistStore() async {
    try {
      final String json =
          SharedPreferenceService.encodeParkingGuardStore(_store);

      await SharedPreferenceService.instance.saveParkingGuardZonesJson(json);

      _storeSignature = json;
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] Failed to save store: $e');
    }
  }

  /// Converts the old single-vehicle keys into the per-vehicle store once.
  Future<void> _migrateLegacyKeys(SharedPreferences prefs) async {
    try {
      final bool active = prefs.getBool(parkingGuardActiveKey) ?? false;
      if (!active) return;

      final int? deviceId = prefs.getInt(parkingGuardDeviceIdKey);
      final double? lat = prefs.getDouble(parkingGuardLatKey);
      final double? lng = prefs.getDouble(parkingGuardLngKey);
      if (deviceId == null || lat == null || lng == null) return;

      final bool breached = prefs.getBool(parkingGuardBreachedKey) ?? false;
      final String name =
          prefs.getString(parkingGuardVehicleNameKey) ?? 'Your vehicle';

      final Map<String, dynamic> store =
          SharedPreferenceService.decodeParkingGuardStore(
        prefs.getString(SharedPreferenceService.keyParkingGuardZones),
      );

      (store['zones'] as Map<String, dynamic>)[deviceId.toString()] =
          <String, dynamic>{
        'lat': lat,
        'lng': lng,
        'radius': parkingGuardRadiusMeters,
        'name': name,
        'breached': breached,
        'awaitingDecision': breached,
        'outsideCount': 0,
        'zoneIds': <int>[],
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };

      await prefs.setString(
        SharedPreferenceService.keyParkingGuardZones,
        SharedPreferenceService.encodeParkingGuardStore(store),
      );

      await prefs.remove(parkingGuardActiveKey);
      await prefs.remove(parkingGuardDeviceIdKey);
      await prefs.remove(parkingGuardLatKey);
      await prefs.remove(parkingGuardLngKey);
      await prefs.remove(parkingGuardVehicleNameKey);
      await prefs.remove(parkingGuardBreachedKey);

      log('[ParkingGuardProvider] Legacy guard migrated for device $deviceId.');
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] Legacy migration failed: $e');
    }
  }

  // ========================================================================
  // BREACH DETECTION (live position, independent of the background isolate)
  // ========================================================================

  /// Call this whenever the selected / live device updates. It re-reads the
  /// shared store and also checks the live position against the zone, so the
  /// dialog does not depend on the background isolate succeeding.
  void checkBreach(DeviceModel device) {
    unawaited(_checkBreachLive(device));
  }

  Future<void> _checkBreachLive(DeviceModel device) async {
    if (_liveCheckBusy) return;
    _liveCheckBusy = true;

    try {
      await _reloadStore();

      final int? id = device.id;
      final double? lat = device.deviceData?.lat;
      final double? lng = device.deviceData?.lng;
      if (id == null || lat == null || lng == null) return;
      if (lat == 0.0 && lng == 0.0) return;

      final dynamic raw = _zones[id.toString()];
      if (raw is! Map<String, dynamic>) return;

      // Already breached / waiting for the user: nothing to detect.
      if (raw['breached'] == true || raw['awaitingDecision'] == true) return;

      final double distance = _distanceMeters(
        _toDouble(raw['lat']) ?? 0.0,
        _toDouble(raw['lng']) ?? 0.0,
        lat,
        lng,
      );
      final double radius =
          _toDouble(raw['radius']) ?? parkingGuardRadiusMeters;
      final int previousOutside = (raw['outsideCount'] as num?)?.toInt() ?? 0;

      if (distance > radius) {
        // Two consecutive readings outside the zone count as exited.
        final int outside = previousOutside + 1;
        raw['outsideCount'] = outside;

        if (outside >= 2) {
          raw['breached'] = true;
          raw['awaitingDecision'] = true;
          log(
            '[ParkingGuardProvider] BREACH (live) device=$id '
            'distance=${distance.toStringAsFixed(1)}m',
          );
        }
      } else if (previousOutside != 0) {
        raw['outsideCount'] = 0;
      } else {
        return; // Nothing changed.
      }

      await _persistStore();
      _syncBuzzer();
      notifyListeners();
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] live breach check failed: $e');
    } finally {
      _liveCheckBusy = false;
    }
  }

  /// Kept for API compatibility. Only silences the in-app buzzer; the breach
  /// state is cleared by [resolveDismiss] / [cleanupAfterEngineKill] after the
  /// user answers.
  void dismissBreachAlert() {
    unawaited(_stopBreachAlarm());
  }

  // ========================================================================
  // PUBLIC TOGGLE (per selected vehicle)
  // ========================================================================

  Future<void> toggleParkingGuard(
    BuildContext context, {
    required DeviceModel? device,
  }) async {
    if (_isProcessingLock) return;

    if (device == null) {
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return;
    }

    final int? deviceId = device.id;
    if (deviceId == null) {
      AppSnackbar.error(context, 'Invalid vehicle — missing device ID.');
      return;
    }

    await _reloadStore(notify: false);

    if (isGuarded(deviceId)) {
      await _deactivate(context, deviceId: deviceId);
      return;
    }

    final double? lat = device.deviceData?.lat;
    final double? lng = device.deviceData?.lng;

    if (lat == null || lng == null || (lat == 0.0 && lng == 0.0)) {
      AppSnackbar.error(
        context,
        'Vehicle location unavailable. Cannot set Parking Guard.',
      );
      return;
    }

    await _activate(
      context,
      deviceId: deviceId,
      lat: lat,
      lng: lng,
      vehicleName:
          (device.plateNumber != null && device.plateNumber!.isNotEmpty)
              ? device.plateNumber!
              : device.name,
    );
  }

  // ========================================================================
  // ACTIVATE
  // ========================================================================

  Future<void> _activate(
    BuildContext context, {
    required int deviceId,
    required double lat,
    required double lng,
    required String vehicleName,
  }) async {
    _setProcessing(true);

    try {
      // One zone per vehicle: remove this vehicle's previous zones first so
      // they can never pile up (server + local).
      await ParkingGuardService.instance.deactivateParkingGuard(
        deviceId: deviceId,
      );

      await ParkingGuardService.instance.activateParkingGuard(
        deviceId: deviceId,
        latitude: lat,
        longitude: lng,
      );

      await _reloadStore(notify: false);

      _zones[deviceId.toString()] = <String, dynamic>{
        'lat': lat,
        'lng': lng,
        'radius': parkingGuardRadiusMeters,
        'name': vehicleName,
        'breached': false,
        'awaitingDecision': false,
        'outsideCount': 0,
        'zoneIds': <int>[],
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };

      await _persistStore();
      notifyListeners();

      // Android 14+: full-screen intents are no longer granted by default, so
      // ask once when the user arms a zone (the alarm needs them).
      try {
        final AndroidFlutterLocalNotificationsPlugin? android =
            FlutterLocalNotificationsPlugin()
                .resolvePlatformSpecificImplementation<
                    AndroidFlutterLocalNotificationsPlugin>();

        await android?.requestFullScreenIntentPermission();
      } catch (e) {
        AppLogger.e(
          '[ParkingGuardProvider] full-screen intent request failed: $e',
        );
      }

      if (context.mounted) {
        AppSnackbar.success(
          context,
          'Parking Guard activated. 100m zone set around the vehicle.',
        );
      }

      log(
        '[ParkingGuardProvider] Parking Guard activated: device=$deviceId '
        'center=($lat,$lng) radius=100m',
      );
    } on AppException catch (e) {
      AppLogger.e(
        '[ParkingGuardProvider] activate AppException: ${e.message}',
        error: e,
      );
      if (context.mounted) AppSnackbar.error(context, e.message);
    } catch (e) {
      AppLogger.e(
        '[ParkingGuardProvider] activate unexpected error: $e',
        error: e,
      );
      if (context.mounted) {
        AppSnackbar.error(context, 'Failed to activate Parking Guard.');
      }
    } finally {
      _setProcessing(false);
    }
  }

  // ========================================================================
  // DEACTIVATE (manual P toggle for the selected vehicle)
  // ========================================================================

  Future<void> _deactivate(
    BuildContext context, {
    required int deviceId,
  }) async {
    _setProcessing(true);

    try {
      await BackgroundServiceManager.stopParkingGuardAlarm(
        deviceId: deviceId,
      );

      bool deleted = true;
      try {
        await ParkingGuardService.instance.deactivateParkingGuard(
          deviceId: deviceId,
        );
      } catch (e) {
        deleted = false;
        AppLogger.e('[ParkingGuardProvider] deactivate delete failed: $e');
      }

      await _reloadStore(notify: false);

      _zones.remove(deviceId.toString());
      if (!deleted) {
        _pendingDelete[deviceId.toString()] =
            DateTime.now().millisecondsSinceEpoch;
      }

      await _persistStore();
      _syncBuzzer();
      notifyListeners();

      if (context.mounted) {
        if (deleted) {
          AppSnackbar.success(context, 'Parking Guard deactivated.');
        } else {
          AppSnackbar.error(
            context,
            'Parking Guard removed on this phone. '
            'Server cleanup will retry automatically.',
          );
        }
      }
    } catch (e) {
      AppLogger.e(
        '[ParkingGuardProvider] deactivate unexpected error: $e',
        error: e,
      );
      if (context.mounted) {
        AppSnackbar.error(context, 'Failed to deactivate Parking Guard.');
      }
    } finally {
      _setProcessing(false);
    }
  }

  // ========================================================================
  // USER DECISION — DISMISS
  // ========================================================================

  /// Dismiss: stops this vehicle's alarm, deletes all its parking zones and
  /// clears its state. Returns true when the server delete succeeded (a failed
  /// delete is queued and retried by the background check).
  Future<bool> resolveDismiss(int deviceId) async {
    bool deleted = true;

    try {
      await BackgroundServiceManager.stopParkingGuardAlarm(
        deviceId: deviceId,
      );

      try {
        await ParkingGuardService.instance.deactivateParkingGuard(
          deviceId: deviceId,
        );
      } catch (e) {
        deleted = false;
        AppLogger.e('[ParkingGuardProvider] dismiss delete failed: $e');
      }

      await _reloadStore(notify: false);

      _zones.remove(deviceId.toString());
      if (!deleted) {
        _pendingDelete[deviceId.toString()] =
            DateTime.now().millisecondsSinceEpoch;
      }

      await _persistStore();
      _syncBuzzer();
      notifyListeners();

      log(
        '[ParkingGuardProvider] Dismiss: device=$deviceId '
        'zones deleted=${deleted ? 'yes' : 'queued for retry'}',
      );
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] dismiss error: $e');
    }

    return deleted;
  }

  // ========================================================================
  // USER DECISION — ENGINE KILL (cleanup only after a confirmed success)
  // ========================================================================

  /// Cleanup after the existing engine-kill flow returned success. The command
  /// itself is untouched — its result is only read by the dialog.
  Future<void> cleanupAfterEngineKill(int deviceId) async {
    try {
      await BackgroundServiceManager.stopParkingGuardAlarm(
        deviceId: deviceId,
      );

      bool deleted = true;
      try {
        await ParkingGuardService.instance.deactivateParkingGuard(
          deviceId: deviceId,
        );
      } catch (e) {
        deleted = false;
        AppLogger.e('[ParkingGuardProvider] engine kill delete failed: $e');
      }

      await _reloadStore(notify: false);

      _zones.remove(deviceId.toString());
      if (!deleted) {
        _pendingDelete[deviceId.toString()] =
            DateTime.now().millisecondsSinceEpoch;
      }

      await _persistStore();
      _syncBuzzer();
      notifyListeners();

      log(
        '[ParkingGuardProvider] Engine Kill cleanup: device=$deviceId '
        'zones deleted=${deleted ? 'yes' : 'queued for retry'}',
      );
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] engine kill cleanup error: $e');
    }
  }

  // ========================================================================
  // RESET (kept for API compatibility)
  // ========================================================================

  Future<void> resetForNewVehicle() async {
    try {
      await _reloadStore(notify: false);

      for (final String id in _zones.keys.toList()) {
        await BackgroundServiceManager.stopParkingGuardAlarm(
          deviceId: int.tryParse(id),
        );
      }

      _store = SharedPreferenceService.decodeParkingGuardStore(null);

      await _persistStore();
      await _stopBreachAlarm();
      notifyListeners();

      log('[ParkingGuardProvider] Parking Guard reset.');
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] reset error: $e');
    }
  }

  // ========================================================================
  // BUZZER CONTROL
  // ========================================================================

  void _syncBuzzer({bool allowStart = true}) {
    final bool anyAwaiting = awaitingDecisionZones.isNotEmpty;

    if (anyAwaiting) {
      if (allowStart && !_isAlarmPlaying) {
        unawaited(_startBreachAlarm());
      }
      return;
    }

    if (_isAlarmPlaying) {
      unawaited(_stopBreachAlarm());
    }
  }

  Future<void> _startBreachAlarm() async {
    if (_isAlarmPlaying) return;
    _isAlarmPlaying = true;

    try {
      await _alarmPlayer.setReleaseMode(ReleaseMode.loop);
      await _alarmPlayer.setVolume(1.0);
      await _alarmPlayer.play(AssetSource(_alarmAsset));

      log('[ParkingGuardProvider] 🔊 Parking Guard buzzer started.');
    } catch (e) {
      _isAlarmPlaying = false;
      AppLogger.e('[ParkingGuardProvider] Buzzer playback error: $e');
    }
  }

  Future<void> _stopBreachAlarm() async {
    _isAlarmPlaying = false;

    try {
      await _alarmPlayer.stop();
      log('[ParkingGuardProvider] 🔇 Parking Guard buzzer stopped.');
    } catch (e) {
      AppLogger.e('[ParkingGuardProvider] Buzzer stop error: $e');
    }
  }

  // ========================================================================
  // PROCESSING + HELPERS
  // ========================================================================

  void _setProcessing(bool value) {
    _isProcessingLock = value;
    notifyListeners();
  }

  double? _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Haversine distance in meters.
  double _distanceMeters(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371000.0;
    final double dLat = (lat2 - lat1) * math.pi / 180.0;
    final double dLng = (lng2 - lng1) * math.pi / 180.0;
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  @override
  void dispose() {
    _reloadTimer?.cancel();
    unawaited(_stopBreachAlarm());
    _alarmPlayer.dispose();
    super.dispose();
  }
}