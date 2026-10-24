import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/providers/parking_guard_provider.dart';
import 'package:track_master/services/vehicle_service.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:latlong2/latlong.dart' as osm;
import 'package:track_master/services/osm_routing_service.dart';
import 'package:track_master/screens/location/components/osm_camera_controller.dart';

/// Distinguishes *why* Tap-Map selection mode was entered, so the confirm
/// button in CustomMap's overlay knows which flow to continue into.
enum TapMapPurpose { shareLocation, etaDestination }

/// Which map/tile provider is currently backing [CustomMap].
/// Google's existing modes (Default/2D/3D/Satellite) are all still driven
/// by [MapType] + [is2DMode] exactly as before — this only decides whether
/// CustomMap renders a GoogleMap or a flutter_map (OSM) widget, and which
/// routing backend feeds the ETA card.
enum MapProviderType { google, osm }

/// Plain data for one vehicle marker, independent of any map SDK's Marker
/// type. Used by CustomMap's OSM branch to build flutter_map Markers from
/// exactly the same selection/animation state that drives the Google
/// markers, without needing google_maps_flutter's BitmapDescriptor.
class OsmVehicleMarkerData {
  const OsmVehicleMarkerData({
    required this.id,
    required this.position,
    required this.headingDegrees,
    required this.iconCategory,
    required this.displayName,
    required this.isOnline,
    required this.speedDisplay,
  });

  final int id;
  final osm.LatLng position;
  final double headingDegrees;
  final String iconCategory; // matches LocationProvider.markerIcons keys
  final String displayName;
  final bool isOnline;
  final String speedDisplay;
}

class LocationProvider extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  List<DeviceModel> _vehicles = [];
  DeviceModel?
      _selectedVehicle; // null by default - bottom sheet opens only when device selected
  String _searchQuery = '';

  // Map callbacks used by other UI widgets (registered internally in setMapController)
  VoidCallback? onZoomIn;
  VoidCallback? onZoomOut;
  VoidCallback? onRecenter;
  VoidCallback? onFlattenCamera;

  // ── Map provider selection (Google vs OpenStreetMap) ────────────────────
  // Existing Google Default/2D/3D/Satellite modes are untouched by this —
  // they keep using _mapType / _is2DMode exactly as before. This flag only
  // decides which widget CustomMap renders and which routing backend the
  // ETA flows use.
  MapProviderType _selectedMapProvider = MapProviderType.google;
  MapProviderType get mapProviderType => _selectedMapProvider;

  /// Set by CustomMap's OSM branch once its flutter_map controller exists.
  /// Mirrors how [mapController] is registered via [setMapController].
  OsmCameraController? osmCameraController;

  void setMapProvider(MapProviderType type) {
    if (_selectedMapProvider == type) return;
    _selectedMapProvider = type;
    notifyListeners();

    // Re-run whatever camera state was active (fleet fit / follow selected
    // vehicle) on the newly active map so switching providers doesn't leave
    // the user looking at the wrong spot.
    if (_isFleetFilterMode) {
      _fitCameraToFleetBounds();
    } else if (_selectedVehicle != null) {
      animateToSelectedVehicle();
    }

    // A provider switch changes which routing backend should serve ETA —
    // if a route is already active, refetch it immediately on the new one.
    if (_isRouteActive) {
      _refreshRoute();
    }
  }

  void setOsmCameraController(OsmCameraController controller) {
    osmCameraController = controller;
    if (_selectedMapProvider == MapProviderType.osm) {
      _rightPersonActive = true;
      animateToSelectedVehicle();
    }
  }

  osm.LatLng _toOsm(LatLng point) => osm.LatLng(point.latitude, point.longitude);

  // Live Map state migrated from custom_map.dart
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  final ValueNotifier<Set<Marker>> markerListenable =
      ValueNotifier<Set<Marker>>(<Marker>{});
  final Map<String, BitmapDescriptor> markerIcons = {};
  bool areIconsLoaded = false;
  double currentZoom = 18.2;
  LatLng? currentMapCenter;
  int? lastSelectedVehicleId;
  int _lastProgrammaticMoveTime = 0;
  bool get isProgrammaticMove {
    final now = DateTime.now().millisecondsSinceEpoch;
    return now - _lastProgrammaticMoveTime < 800;
  }

  set isProgrammaticMove(bool value) {
    if (value) {
      _lastProgrammaticMoveTime = DateTime.now().millisecondsSinceEpoch;
      _isUserInteracting = false; // Reset user interaction flag immediately
    } else {
      _lastProgrammaticMoveTime = 0;
    }
  }

  final Map<int, LatLng> lastKnownGoodPosition = {};

  // ── Continuous "dead reckoning" tracking state ──────────────────────────
  final Map<int, LatLng> _targetPositions = {};
  final Map<int, double> _targetAngles = {};
  final Map<int, double> _targetSpeedsMps = {};
  final Map<int, DateTime> _lastFixTime = {};
  final Map<int, LatLng> _animatedPositions = {};
  final Map<int, double> _animatedAngles = {};

  Timer? _liveMarkerTimer;
  int _lastFollowCameraMoveMs = 0;

  // Real-time status duration ticking state
  int _lastStatusDurationSeconds = 0;
  DateTime? _lastStatusDurationUpdateTime;
  int? _selectedVehicleIdForDuration;
  Timer? _durationTickerTimer;

  // Scroll controller for vehicle selector bar (UI-driven, but kept here to avoid UI creation rule)
  final ScrollController selectorScrollController = ScrollController();

  // Polling & sync timer references
  Timer? _silentUpdateTimer;
  VehiclesProvider? _vehiclesProvider;
  ParkingGuardProvider? _parkingGuardProvider;

  static const int _liveAnimationFrameMs = 16;
  static const int _followCameraIntervalMs = _liveAnimationFrameMs;
  static const double _minMovementMeters = 5.0;
  static const double _maxPlausibleSpeedMps = 100.0;
  static const double _iconHeadingOffsetDegrees = 0.0;

  bool _isSendingCommand = false;
  bool get isSendingCommand => _isSendingCommand;

  bool _isLocking = false;
  bool get isLocking => _isLocking;

  bool _isUnlocking = false;
  bool get isUnlocking => _isUnlocking;

  bool _isConfirmingCommand = false;
  bool get isConfirmingCommand => _isConfirmingCommand;

  Timer? _confirmationCountdownTimer;
  int _confirmationSecondsElapsed = 0;
  int get confirmationSecondsElapsed => _confirmationSecondsElapsed;
  int get confirmationSecondsRemaining =>
      (_engineConfirmationTimeout.inSeconds - _confirmationSecondsElapsed)
          .clamp(0, _engineConfirmationTimeout.inSeconds);

  void _startConfirmationCountdown() {
    _confirmationSecondsElapsed = 0;
    _confirmationCountdownTimer?.cancel();
    _confirmationCountdownTimer =
        Timer.periodic(const Duration(seconds: 1), (_) {
      _confirmationSecondsElapsed++;
      notifyListeners();
    });
  }

  void _stopConfirmationCountdown() {
    _confirmationCountdownTimer?.cancel();
    _confirmationCountdownTimer = null;
    _confirmationSecondsElapsed = 0;
  }

  // Use isLocked (device-reported blocked XML tag) instead of the
  // composite isEngineOn signal so the buttons reflect the actual
  // engine-kill state rather than a derived value that also includes
  // speed and online status.
  bool get isEngineKillDisabled {
    final vehicle = _selectedVehicle;
    if (vehicle == null) return true;
    if (_isSendingCommand || _isConfirmingCommand) return true;
    return vehicle.isLocked;
  }

  bool get isEngineResumeDisabled {
    final vehicle = _selectedVehicle;
    if (vehicle == null) return true;
    if (_isSendingCommand || _isConfirmingCommand) return true;
    return !vehicle.isLocked;
  }

  bool _leftLockActive = true;
  bool _leftPlayActive = true;
  bool _leftChartActive = false;
  bool _leftInfoActive = false;
  bool _leftParkingActive = false;

  bool _rightLayersActive = false;
  bool _rightTrafficActive = true;
  bool _rightDirectionsActive = false;
  bool _rightPersonActive = true;
  bool _rightShareActive = false;

  MapType _mapType = MapType.normal;

  // ══════════════════════════════════════════════════════════════════════
  // NEW — FLEET FILTER MODE (multi-vehicle status view)
  // ══════════════════════════════════════════════════════════════════════

  bool _isFleetFilterMode = false;
  bool get isFleetFilterMode => _isFleetFilterMode;

  VehicleStatus? _fleetStatusFilter; // null == "All"
  VehicleStatus? get fleetStatusFilter => _fleetStatusFilter;

  int get fleetAllCount => _vehicles.length;
  int get fleetRunningCount =>
      _vehicles.where((v) => v.status == VehicleStatus.running).length;
  int get fleetIdleCount =>
      _vehicles.where((v) => v.status == VehicleStatus.idle).length;
  int get fleetStoppedCount =>
      _vehicles.where((v) => v.status == VehicleStatus.stopped).length;
  int get fleetOfflineCount =>
      _vehicles.where((v) => v.status == VehicleStatus.noData).length;

  List<DeviceModel> get _fleetFilteredVehicles {
    if (_fleetStatusFilter == null) return _vehicles;
    return _vehicles.where((v) => v.status == _fleetStatusFilter).toList();
  }

  /// Enters fleet filter mode and shows every vehicle matching [status].
  /// Pass null for "All". Does not affect single-vehicle selection state —
  /// selectVehicle()/clearSelection() are untouched and still work exactly
  /// as before once fleet mode is exited.
  void setFleetFilter(VehicleStatus? status) {
    _isFleetFilterMode = true;
    _fleetStatusFilter = status;

    // Multi-vehicle view can't "follow" one car — stop that behavior
    // cleanly instead of fighting it every animation frame.
    _rightPersonActive = false;
    _lastFollowTarget = null;

    buildMarkers();
    notifyListeners();
    _fitCameraToFleetBounds();
  }

  /// Leaves fleet filter mode. Does NOT move the camera itself — callers
  /// (e.g. selectVehicle) drive the camera afterward as they already did.
  void exitFleetFilterMode() {
    if (!_isFleetFilterMode) return;
    _isFleetFilterMode = false;
    _fleetStatusFilter = null;
  }

  Future<void> _fitCameraToFleetBounds() async {
    final vehicles = _fleetFilteredVehicles;
    if (vehicles.isEmpty) return;

    if (_selectedMapProvider == MapProviderType.osm) {
      final osmController = osmCameraController;
      if (osmController == null) return;

      if (vehicles.length == 1) {
        final coord = _getCoordinatesForVehicle(vehicles.first);
        await osmController.animateTo(_toOsm(coord), 15.0);
        return;
      }

      double? minLat, maxLat, minLng, maxLng;
      for (final v in vehicles) {
        final coord = _getCoordinatesForVehicle(v);
        minLat = (minLat == null) ? coord.latitude : math.min(minLat, coord.latitude);
        maxLat = (maxLat == null) ? coord.latitude : math.max(maxLat, coord.latitude);
        minLng = (minLng == null) ? coord.longitude : math.min(minLng, coord.longitude);
        maxLng = (maxLng == null) ? coord.longitude : math.max(maxLng, coord.longitude);
      }
      if (minLat == null) return;

      try {
        osmController.fitBoundsFromCorners(
          osm.LatLng(minLat, minLng!),
          osm.LatLng(maxLat!, maxLng!),
        );
      } catch (e) {
        log('Error fitting OSM camera to fleet bounds: $e');
      }
      return;
    }

    final controller = mapController;
    if (controller == null) return;

    if (vehicles.length == 1) {
      final coord = _getCoordinatesForVehicle(vehicles.first);
      isProgrammaticMove = true;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: coord, zoom: 15.0, bearing: 0.0, tilt: 0.0),
        ),
      );
      return;
    }

    double? minLat, maxLat, minLng, maxLng;
    for (final v in vehicles) {
      final coord = _getCoordinatesForVehicle(v);
      minLat =
          (minLat == null) ? coord.latitude : math.min(minLat, coord.latitude);
      maxLat =
          (maxLat == null) ? coord.latitude : math.max(maxLat, coord.latitude);
      minLng = (minLng == null)
          ? coord.longitude
          : math.min(minLng, coord.longitude);
      maxLng = (maxLng == null)
          ? coord.longitude
          : math.max(maxLng, coord.longitude);
    }
    if (minLat == null) return;

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng!),
      northeast: LatLng(maxLat!, maxLng!),
    );

    isProgrammaticMove = true;
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 80.0),
      );
    } catch (e) {
      // Can throw if called before the map has finished laying out —
      // safe to ignore, the next filter tap or camera event will retry.
      log('Error fitting camera to fleet bounds: $e');
    }
  }

  // ══════════════════════════════════════════════════════════════════════
  // END NEW — FLEET FILTER MODE
  // ══════════════════════════════════════════════════════════════════════

  bool _is2DMode = true;
  bool get is2DMode => _is2DMode;

  LocationProvider() {
    searchController.addListener(_onSearchChanged);
    // CHANGED — these used to be assigned inside setMapController() and
    // therefore only ever drove the Google camera. Wiring them once here,
    // as methods that branch on _selectedMapProvider, means the same
    // zoom/recenter/flatten buttons in right_floating_actions.dart keep
    // working no matter which map provider is currently displayed.
    onZoomIn = _zoomIn;
    onZoomOut = _zoomOut;
    onRecenter = _handleRecenter;
    onFlattenCamera = _handleFlattenCamera;
  }

  void _zoomIn() {
    currentZoom = (currentZoom + 1.0).clamp(3.0, 21.0).toDouble();
    if (_selectedMapProvider == MapProviderType.osm) {
      osmCameraController?.zoomTo(currentZoom);
    } else {
      mapController?.animateCamera(CameraUpdate.zoomTo(currentZoom));
    }
    notifyListeners();
  }

  void _zoomOut() {
    currentZoom = (currentZoom - 1.0).clamp(3.0, 21.0).toDouble();
    if (_selectedMapProvider == MapProviderType.osm) {
      osmCameraController?.zoomTo(currentZoom);
    } else {
      mapController?.animateCamera(CameraUpdate.zoomTo(currentZoom));
    }
    notifyListeners();
  }

  void _handleRecenter() {
    if (_isFleetFilterMode) {
      _fitCameraToFleetBounds();
      return;
    }
    _rightPersonActive = true;
    buildMarkers();
    notifyListeners();
    animateToSelectedVehicle();
  }

  void _handleFlattenCamera() {
    flattenCamera();
  }

  Future<bool> sendLockUnlockCommand(int deviceId, bool lock) async {
    if (lock) {
      _isLocking = true;
    } else {
      _isUnlocking = true;
    }
    _isSendingCommand = true;
    notifyListeners();
    try {
      final type = lock ? 'engineStop' : 'engineResume';
      final success =
          await VehicleService.instance.sendGprsCommand(deviceId, type);
      return success;
    } catch (e) {
      log('Error sending GPRS command: $e');
      return false;
    } finally {
      _isSendingCommand = false;
      _isLocking = false;
      _isUnlocking = false;
      notifyListeners();
    }
  }

  List<DeviceModel> get vehicles => _vehicles;
  DeviceModel? get selectedVehicle => _selectedVehicle;

  /// Looks up a vehicle by id (the Parking Guard dialog needs the
  /// breached one). Returns null when it is not in the list.
  DeviceModel? vehicleById(int? id) {
    if (id == null) return null;
    for (final DeviceModel vehicle in _vehicles) {
      if (vehicle.id == id) return vehicle;
    }
    return null;
  }
  String get searchQuery => _searchQuery;

  bool get leftLockActive => _leftLockActive;
  bool get leftPlayActive => _leftPlayActive;
  bool get leftChartActive => _leftChartActive;
  bool get leftInfoActive => _leftInfoActive;
  bool get leftParkingActive => _leftParkingActive;

  bool get rightLayersActive => _rightLayersActive;
  bool get rightTrafficActive => _rightTrafficActive;
  bool get rightDirectionsActive => _rightDirectionsActive;
  bool get rightPersonActive => _rightPersonActive;
  bool get rightShareActive => _rightShareActive;
  MapType get mapType => _mapType;

  bool _isUserInteracting = false;
  bool get isUserInteracting => _isUserInteracting;

  void setUserInteracting(bool val) {
    _isUserInteracting = val;
  }

  String get panelDisplayName {
    final v = _selectedVehicle;
    if (v == null) return '';
    return (v.plateNumber != null && v.plateNumber!.isNotEmpty)
        ? v.plateNumber!
        : v.name;
  }

  String get panelStatusLabel {
    switch (_selectedVehicle?.status) {
      case VehicleStatus.running:
        return 'Moving';
      case VehicleStatus.idle:
        return 'Idle';
      case VehicleStatus.stopped:
        return 'Stopped';
      default:
        return 'Offline';
    }
  }

  String get panelStatusValue {
    final vehicle = _selectedVehicle;
    if (vehicle == null) return '00:00:00';

    if (_lastStatusDurationUpdateTime != null &&
        _selectedVehicleIdForDuration == vehicle.id) {
      final int elapsed =
          DateTime.now().difference(_lastStatusDurationUpdateTime!).inSeconds;
      final int currentSeconds = _lastStatusDurationSeconds + elapsed;
      return _formatSecondsToDuration(currentSeconds);
    }

    switch (vehicle.status) {
      case VehicleStatus.running:
        return vehicle.driveDuration;
      case VehicleStatus.idle:
        return vehicle.idleDuration;
      case VehicleStatus.stopped:
        return vehicle.parkedDuration;
      default:
        return '00:00:00';
    }
  }

  int _parseDurationToSeconds(String durationStr) {
    if (durationStr == '-' || durationStr.isEmpty) return 0;
    final parts = durationStr.split(':');
    if (parts.length != 3) return 0;
    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;
    final seconds = int.tryParse(parts[2]) ?? 0;
    return hours * 3600 + minutes * 60 + seconds;
  }

  String _formatSecondsToDuration(int totalSeconds) {
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    return "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  void _updateStatusDurationState(DeviceModel? vehicle) {
    if (vehicle == null) {
      _lastStatusDurationUpdateTime = null;
      _selectedVehicleIdForDuration = null;
      return;
    }

    String durationStr = '00:00:00';
    switch (vehicle.status) {
      case VehicleStatus.running:
        durationStr = vehicle.driveDuration;
        break;
      case VehicleStatus.idle:
        durationStr = vehicle.idleDuration;
        break;
      case VehicleStatus.stopped:
        durationStr = vehicle.parkedDuration;
        break;
      default:
        durationStr = '00:00:00';
    }

    final int seconds = _parseDurationToSeconds(durationStr);

    if (_selectedVehicleIdForDuration != vehicle.id ||
        _lastStatusDurationSeconds != seconds ||
        _lastStatusDurationUpdateTime == null) {
      _lastStatusDurationSeconds = seconds;
      _lastStatusDurationUpdateTime = DateTime.now();
      _selectedVehicleIdForDuration = vehicle.id;
    }
  }

  void _startDurationTicker() {
    _durationTickerTimer?.cancel();
    _durationTickerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_selectedVehicle != null) {
        notifyListeners();
      } else {
        _durationTickerTimer?.cancel();
        _durationTickerTimer = null;
      }
    });
  }

  void _stopDurationTicker() {
    _durationTickerTimer?.cancel();
    _durationTickerTimer = null;
  }

  String get panelAccStatus =>
      (_selectedVehicle?.isEngineOn ?? false) ? 'On' : 'Off';

  double? get panelBatteryVal =>
      _selectedVehicle?.deviceData?.batteryPercentage;

  bool get panelIsBatteryConnected => _selectedVehicle?.isCharging ?? false;

  String get panelBatteryText {
    final val = panelBatteryVal;
    return (val != null && val > 0) ? '${val.round()}%' : 'N/A';
  }

  String get panelExpirationText {
    final v = _selectedVehicle;
    if (v == null) return '-';
    if (v.expirationDate == null || v.expirationDate!.isEmpty) return 'Never';
    try {
      final d = DateTime.parse(v.expirationDate!);
      return '${d.day.toString().padLeft(2, '0')}/'
          '${d.month.toString().padLeft(2, '0')}/'
          '${d.year}';
    } catch (_) {
      return v.expirationDate!.split(' ').first;
    }
  }

  String get panelTodayMileageText => '${_selectedVehicle?.todayKm ?? '0'} Km';

  String get panelTotalMileageText {
    final dist = _selectedVehicle?.deviceData?.mileage ??
        _selectedVehicle?.totalDistance ??
        0.0;
    return '${dist.toStringAsFixed(2)} Km';
  }

  String get travelDistance => '${_selectedVehicle?.todayKm ?? '0'} Km';
  String get travelMaxSpeed => _selectedVehicle?.maxSpeedDisplay ?? '-';
  String get travelFuelUsed => '${_selectedVehicle?.todayLtr ?? '0.0'} liters';
  String get travelFuelCost => 'Rs.${_selectedVehicle?.todayPkr ?? '0'}';
  String get travelRunningTime => _selectedVehicle?.driveDuration ?? '--:--:--';
  String get travelStopTime => _selectedVehicle?.parkedDuration ?? '--:--:--';

  List<DeviceModel> get filteredVehicles {
    final query = _searchQuery.toLowerCase().trim();
    if (query.isEmpty) {
      return _vehicles;
    }
    return _vehicles.where((v) {
      return v.searchableText.contains(query) ||
          v.displayAddress.toLowerCase().contains(query);
    }).toList();
  }

  void _onSearchChanged() {
    _searchQuery = searchController.text;
    notifyListeners();
  }

  void startTracking(
      VehiclesProvider vehiclesProvider, ParkingGuardProvider parkingGuard) {
    _vehiclesProvider = vehiclesProvider;
    _parkingGuardProvider = parkingGuard;
    _vehiclesProvider?.addListener(_syncDevicesToLocationProvider);
    _syncDevicesToLocationProvider();
  }

  void stopTracking() {
    _liveMarkerTimer?.cancel();
    _liveMarkerTimer = null;

    _vehiclesProvider?.removeListener(_syncDevicesToLocationProvider);
    _vehiclesProvider = null;
    _parkingGuardProvider = null;

    _targetPositions.clear();
    _targetAngles.clear();
    _targetSpeedsMps.clear();
    _lastFixTime.clear();
    _animatedPositions.clear();
    _animatedAngles.clear();

    _stopDurationTicker();
    _updateStatusDurationState(null);
  }

  void _syncDevicesToLocationProvider() {
    if (_vehiclesProvider == null || _parkingGuardProvider == null) return;
    updateDevices(
      devices: _vehiclesProvider!.allDevices,
      parkingGuard: _parkingGuardProvider!,
    );
  }

  void setMapController(GoogleMapController controller) {
    mapController = controller;
    if (_selectedMapProvider == MapProviderType.google) {
      _rightPersonActive = true;
      animateToSelectedVehicle();
    }
  }

  Future<void> loadMarkerIcons() async {
    if (areIconsLoaded) return;
    const int iconSize = 32;
    const int revoIconSize = 52;
        const int truckIconSize = 58; // was 32 (shared iconSize) — raise/lower to taste
    try {
      final results = await Future.wait([
        _getBitmapDescriptorFromAsset('assets/Images/car2.png', 24),
        _getBitmapDescriptorFromAsset('assets/Images/revo.png', revoIconSize),
        _getBitmapDescriptorFromAsset(
            'assets/icons/vehicles/bike.png', iconSize),
                _getBitmapDescriptorFromAsset(
            'assets/icons/vehicles/truck.png', truckIconSize),
        _getBitmapDescriptorFromAsset(
            'assets/icons/bottom/arrow.png', iconSize),
      ]);

      markerIcons['car'] = results[0];
      markerIcons['revo'] = results[1];
      markerIcons['bike'] = results[2];
      markerIcons['truck'] = results[3];
      markerIcons['arrow'] = results[4];

      areIconsLoaded = true;
      buildMarkers();
      notifyListeners();
      animateToSelectedVehicle();
    } catch (e) {
      log('Error loading marker icons: $e');
    }
  }

  Future<BitmapDescriptor> _getBitmapDescriptorFromAsset(
      String path, int width) async {
    try {
      final ByteData data = await rootBundle.load(path);
      final ui.Codec codec = await ui
          .instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
      final ui.FrameInfo fi = await codec.getNextFrame();
      final ByteData? pngBytes =
          await fi.image.toByteData(format: ui.ImageByteFormat.png);
      if (pngBytes == null) return BitmapDescriptor.defaultMarker;
      return BitmapDescriptor.bytes(pngBytes.buffer.asUint8List());
    } catch (e) {
      log('Failed to load asset: $path, error: $e');
      return BitmapDescriptor.defaultMarker;
    }
  }

  LatLng getCoordinatesForVehicle(DeviceModel vehicle) {
    return _getCoordinatesForVehicle(vehicle);
  }

  double _normalizeHeading(double rawDegrees) {
    double a = (rawDegrees + _iconHeadingOffsetDegrees) % 360.0;
    if (a < 0) a += 360.0;
    return a;
  }

  double _bearingBetween(LatLng from, LatLng to) {
    final double lat1 = _rad(from.latitude);
    final double lat2 = _rad(to.latitude);
    final double dLng = _rad(to.longitude - from.longitude);
    final double y = math.sin(dLng) * math.cos(lat2);
    final double x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return _normalizeHeading(math.atan2(y, x) * 180.0 / math.pi);
  }

  double _headingLerp(double start, double target, double t) {
    double diff = target - start;
    while (diff < -180.0) {
      diff += 360.0;
    }
    while (diff > 180.0) {
      diff -= 360.0;
    }
    return _normalizeHeading(start + diff * t);
  }

  double _headingDeltaAbs(double start, double target) {
    double diff = target - start;
    while (diff < -180.0) {
      diff += 360.0;
    }
    while (diff > 180.0) {
      diff -= 360.0;
    }
    return diff.abs();
  }

  double _smoothTurnT(double t) {
    return t * t * (3.0 - 2.0 * t);
  }

  LatLng _projectForward(LatLng start, double headingDegrees, double distanceMeters) {
    const double earthRadius = 6371000.0;
    final double headingRad = headingDegrees * math.pi / 180.0;
    final double latRad = start.latitude * math.pi / 180.0;
    final double lngRad = start.longitude * math.pi / 180.0;
    final double angularDistance = distanceMeters / earthRadius;

    final double newLatRad = math.asin(
      math.sin(latRad) * math.cos(angularDistance) +
          math.cos(latRad) * math.sin(angularDistance) * math.cos(headingRad),
    );
    final double newLngRad = lngRad +
        math.atan2(
          math.sin(headingRad) * math.sin(angularDistance) * math.cos(latRad),
          math.cos(angularDistance) - math.sin(latRad) * math.sin(newLatRad),
        );

    return LatLng(newLatRad * 180.0 / math.pi, newLngRad * 180.0 / math.pi);
  }

  double _speedToMps(double speedKmh) {
    if (!speedKmh.isFinite) return 0.0;
    return math.max(0.0, speedKmh).toDouble() / 3.6;
  }

  LatLng _getCoordinatesForVehicle(DeviceModel vehicle) {
    final int idVal = vehicle.id ?? 0;
    final double? lat = vehicle.deviceData?.lat;
    final double? lng = vehicle.deviceData?.lng;
    final bool hasValidFix =
        lat != null && lng != null && lat != 0.0 && lng != 0.0;

    if (hasValidFix) {
      final LatLng fix = LatLng(lat, lng);
      lastKnownGoodPosition[idVal] = fix;
      return fix;
    }

    final LatLng? lastGood = lastKnownGoodPosition[idVal];
    if (lastGood != null) {
      return lastGood;
    }

    return const LatLng(33.6844, 73.0479);
  }

  /// Which vehicles should currently be shown as markers. Shared by
  /// buildMarkers() (Google) and osmVehicleMarkers (OSM) so both map
  /// providers always agree on fleet-mode/single-vehicle selection rules.
  List<DeviceModel> _vehiclesToDisplay() {
    return _isFleetFilterMode
        ? _fleetFilteredVehicles
        : (_selectedVehicle != null
            ? _vehicles.where((v) => v.id == _selectedVehicle!.id).toList()
            : _vehicles);
  }

  void buildMarkers() {
    if (!areIconsLoaded) return;
    final Set<Marker> newMarkers = {};

    // CHANGED — fleet mode is now a third branch, checked first.
    // The single-vehicle branch and the "nothing selected" branch below
    // are both completely unchanged from before.
    final List<DeviceModel> vehiclesToShow = _vehiclesToDisplay();

    for (var vehicle in vehiclesToShow) {
      final int? id = vehicle.id;
      final LatLng target = _getCoordinatesForVehicle(vehicle);
      final LatLng coord = _animatedPositions[id ?? 0] ?? target;
      final double angle = _animatedAngles[id ?? 0] ??
          _normalizeHeading(vehicle.deviceData?.angle ?? 0.0);

      final String displayName =
          (vehicle.plateNumber != null && vehicle.plateNumber!.isNotEmpty)
              ? vehicle.plateNumber!
              : vehicle.name;

      final String cat = vehicle.resolvedIconType;
      BitmapDescriptor icon = markerIcons[cat] ??
          (cat == 'motorcycle' ? markerIcons['bike'] : null) ??
          markerIcons['car'] ??
          BitmapDescriptor.defaultMarker;

      final bool markerFlat = true;
      final double markerRotation = angle;

      newMarkers.add(
        Marker(
          markerId: MarkerId(id?.toString() ?? vehicle.name),
          position: coord,
          rotation: markerRotation,
          anchor: const Offset(0.5, 0.5),
          flat: markerFlat,
          infoWindow: InfoWindow(
            title: displayName,
            snippet: vehicle.isOnline
                ? 'Online • ${vehicle.speedDisplay}'
                : 'Offline',
          ),
          icon: icon,
        ),
      );
    }
    markers = newMarkers;
    markerListenable.value = newMarkers;
  }

  /// OSM equivalent of buildMarkers()/markerListenable — same vehicle
  /// selection + same live-animated positions/headings, just returned as
  /// plain data instead of a google_maps_flutter Marker so CustomMap's OSM
  /// branch can render them with flutter_map's Marker widget.
  List<OsmVehicleMarkerData> get osmVehicleMarkers {
    final List<OsmVehicleMarkerData> result = [];
    for (final vehicle in _vehiclesToDisplay()) {
      final int? id = vehicle.id;
      final LatLng target = _getCoordinatesForVehicle(vehicle);
      final LatLng coord = _animatedPositions[id ?? 0] ?? target;
      final double angle = _animatedAngles[id ?? 0] ??
          _normalizeHeading(vehicle.deviceData?.angle ?? 0.0);
      final String displayName =
          (vehicle.plateNumber != null && vehicle.plateNumber!.isNotEmpty)
              ? vehicle.plateNumber!
              : vehicle.name;

      result.add(
        OsmVehicleMarkerData(
          id: id ?? 0,
          position: _toOsm(coord),
          headingDegrees: angle,
          iconCategory: vehicle.resolvedIconType,
          displayName: displayName,
          isOnline: vehicle.isOnline,
          speedDisplay: vehicle.speedDisplay,
        ),
      );
    }
    return result;
  }

  bool _prepareMarkerAnimations() {
    if (!areIconsLoaded) return false;

    final DateTime now = DateTime.now();

    for (final DeviceModel vehicle in _vehicles) {
      final int id = vehicle.id ?? 0;
      final LatLng target = _getCoordinatesForVehicle(vehicle);

      final double? lat = vehicle.deviceData?.lat;
      final double? lng = vehicle.deviceData?.lng;
      final bool hasRealFix =
          lat != null && lng != null && lat != 0.0 && lng != 0.0;
      if (!hasRealFix) continue;

      final LatLng? previousTarget = _targetPositions[id];
      final double? previousHeading = _targetAngles[id];
      final DateTime? previousFixTime = _lastFixTime[id];

      if (previousTarget != null && previousFixTime != null) {
        final double distance = _calculateDistance(
          previousTarget.latitude,
          previousTarget.longitude,
          target.latitude,
          target.longitude,
        );
        final double elapsedSeconds = math.max(
          0.001,
          now.difference(previousFixTime).inMilliseconds / 1000.0,
        ).toDouble();
        final double allowedDistance = math.max(
          250.0,
          _maxPlausibleSpeedMps * elapsedSeconds,
        ).toDouble();

        if (distance > allowedDistance) {
          final double heading = _resolveGpsHeading(
            vehicle,
            previousPosition: null,
            previousHeading: null,
            currentPosition: target,
            isMoving: false,
          );
          _targetPositions[id] = target;
          _targetAngles[id] = heading;
          _targetSpeedsMps[id] = _speedToMps(vehicle.currentSpeed);
          _lastFixTime[id] = now;
          _animatedPositions[id] = target;
          _animatedAngles[id] = heading;
          continue;
        }

        if (distance < _minMovementMeters) {
          _targetSpeedsMps[id] = _speedToMps(vehicle.currentSpeed);
          _lastFixTime[id] = now;
          continue;
        }
      }

      final bool isMoving = vehicle.currentSpeed > 5.0;
      final double heading = _resolveGpsHeading(
        vehicle,
        previousPosition: previousTarget,
        previousHeading: previousHeading,
        currentPosition: target,
        isMoving: isMoving,
      );

      _targetPositions[id] = target;
      _targetAngles[id] = heading;
      _targetSpeedsMps[id] = _speedToMps(vehicle.currentSpeed);
      _lastFixTime[id] = now;

      if (!_animatedPositions.containsKey(id)) {
        _animatedPositions[id] = target;
        _animatedAngles[id] = heading;
      }
    }

    return _targetPositions.isNotEmpty;
  }

  double _resolveGpsHeading(
    DeviceModel vehicle, {
    required LatLng? previousPosition,
    required double? previousHeading,
    required LatLng currentPosition,
    required bool isMoving,
  }) {
    final double? rawAngle = vehicle.deviceData?.angle;
    final bool hasTrackerHeading =
        rawAngle != null && rawAngle.isFinite && rawAngle >= 0.0;

    if (isMoving && hasTrackerHeading) {
      return _normalizeHeading(rawAngle!);
    }

    if (isMoving && previousPosition != null) {
      final double movedMeters = _calculateDistance(
        previousPosition.latitude,
        previousPosition.longitude,
        currentPosition.latitude,
        currentPosition.longitude,
      );
      if (movedMeters >= _minMovementMeters) {
        return _bearingBetween(previousPosition, currentPosition);
      }
    }

    if (previousHeading != null) return previousHeading;

    return hasTrackerHeading ? _normalizeHeading(rawAngle!) : 0.0;
  }

  void _startLiveMarkerAnimation() {
    _liveMarkerTimer ??= Timer.periodic(
      const Duration(milliseconds: _liveAnimationFrameMs),
      (_) => _tickLiveMarkerAnimation(),
    );
  }

  void _tickLiveMarkerAnimation() {
    if (_targetPositions.isEmpty) return;

    const double dtSeconds = _liveAnimationFrameMs / 1000.0;
    const double headingTimeConstant = 0.45;
    final double headingFollowFactor =
        1 - math.exp(-dtSeconds / headingTimeConstant);
    const double correctionTimeConstant = 2.2;
    final double correctionFactor =
        1 - math.exp(-dtSeconds / correctionTimeConstant);

    for (final int id in _targetPositions.keys) {
      final LatLng target = _targetPositions[id]!;
      final double targetHeading = _targetAngles[id] ?? 0.0;
      final double speedMps = _targetSpeedsMps[id] ?? 0.0;

      final LatLng current = _animatedPositions[id] ?? target;
      final double currentHeading = _animatedAngles[id] ?? targetHeading;

      final double distanceToTarget = _calculateDistance(
        current.latitude,
        current.longitude,
        target.latitude,
        target.longitude,
      );

      if (distanceToTarget > 1000.0) {
        _animatedPositions[id] = target;
        _animatedAngles[id] = targetHeading;
        continue;
      }

      final double newHeading =
          _headingLerp(currentHeading, targetHeading, headingFollowFactor);

      LatLng projected = current;
      if (speedMps > 0.5) {
        final double stepMeters = speedMps * dtSeconds;
        projected = _projectForward(current, newHeading, stepMeters);
      }

      _animatedPositions[id] = LatLng(
        projected.latitude + (target.latitude - projected.latitude) * correctionFactor,
        projected.longitude +
            (target.longitude - projected.longitude) * correctionFactor,
      );
      _animatedAngles[id] = newHeading;
    }

    buildMarkers();
    _followSelectedVehicle();
  }

  double _getSafeVisibleRadius(LatLng center, double zoom) {
    const double earthRadius = 6371008.0;
    final double cosLat = math.cos(center.latitude * math.pi / 180.0);
    final double metersPerPixel =
        (2.0 * math.pi * earthRadius * cosLat) / (256.0 * math.pow(2.0, zoom));
    return 130.0 * metersPerPixel;
  }

  LatLng? _lastFollowTarget;

  void _followSelectedVehicle() {
    // NEW — during fleet mode, don't fight the fleet-fit camera every
    // animation frame. Single-vehicle following resumes automatically
    // once fleet mode is exited (e.g. via selectVehicle()).
    if (_isFleetFilterMode) return;

    final vehicle = _selectedVehicle;
    if (vehicle == null || !_rightPersonActive) return;

    final int id = vehicle.id ?? 0;
    final LatLng position =
        _animatedPositions[id] ?? _getCoordinatesForVehicle(vehicle);

    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastFollowCameraMoveMs < _followCameraIntervalMs) {
      return;
    }
    _lastFollowCameraMoveMs = now;
    _lastFollowTarget = position;

    if (_selectedMapProvider == MapProviderType.osm) {
      // Immediate move (not animateTo) — this runs on every ~16ms
      // animation frame, same cadence as the Google branch below, and a
      // tween per frame would be wasted work fighting itself.
      osmCameraController?.moveImmediate(_toOsm(position), currentZoom);
      return;
    }

    final controller = mapController;
    if (controller == null) return;

    isProgrammaticMove = true;
    controller.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position,
          zoom: currentZoom,
          bearing: 0.0,
          tilt: is2DMode ? 0.0 : 45.0,
        ),
      ),
    );
  }

  void checkAndDisableFollowMode(LatLng mapCenter) {
    // NEW — fleet mode has no "follow" concept to disable.
    if (_isFleetFilterMode) return;

    if (!_rightPersonActive) return;
    if (_selectedVehicle == null) return;
    if (isProgrammaticMove) return;

    final LatLng referencePoint = _lastFollowTarget ??
        (_animatedPositions[_selectedVehicle!.id] ??
            _getCoordinatesForVehicle(_selectedVehicle!));

    final double dist = _calculateDistance(
      mapCenter.latitude,
      mapCenter.longitude,
      referencePoint.latitude,
      referencePoint.longitude,
    );

    if (dist > 60.0) {
      _rightPersonActive = false;
      _lastFollowTarget = null;
      buildMarkers();
      notifyListeners();
    }
  }

  void updateDevices({
    required List<DeviceModel> devices,
    required ParkingGuardProvider parkingGuard,
  }) {
    bool changed = false;

    if (_vehicles.length != devices.length) {
      changed = true;
    } else {
      for (int i = 0; i < devices.length; i++) {
        if (_vehicles[i].id != devices[i].id ||
            _vehicles[i].deviceData?.lat != devices[i].deviceData?.lat ||
            _vehicles[i].deviceData?.lng != devices[i].deviceData?.lng ||
            _vehicles[i].deviceData?.speed != devices[i].deviceData?.speed ||
            _vehicles[i].isOnline != devices[i].isOnline) {
          changed = true;
          break;
        }
      }
    }

    _vehicles = devices;

    bool selectedVehicleChanged = false;

    if (_selectedVehicle != null) {
      final index = devices.indexWhere((d) => d.id == _selectedVehicle!.id);
      if (index != -1) {
        final updatedVehicle = devices[index];
        _updateStatusDurationState(updatedVehicle);
        _startDurationTicker();
        if (_selectedVehicle != updatedVehicle) {
          _selectedVehicle = updatedVehicle;
          _leftParkingActive = _selectedVehicle!.isParked;
          changed = true;
        }
      }
    } else {
      _stopDurationTicker();
      _updateStatusDurationState(null);
    }

    if (_selectedVehicle == null && devices.isNotEmpty) {
      DeviceModel selected = devices.first;
      if (devices.length > 1) {
        final d0HasCoords = devices[0].deviceData?.lat != null &&
            devices[0].deviceData?.lng != null &&
            devices[0].deviceData?.lat != 0.0 &&
            devices[0].deviceData?.lng != 0.0;
        final d1HasCoords = devices[1].deviceData?.lat != null &&
            devices[1].deviceData?.lng != null &&
            devices[1].deviceData?.lat != 0.0 &&
            devices[1].deviceData?.lng != 0.0;
        if (!d0HasCoords && d1HasCoords) {
          selected = devices[1];
        }
      }
      _selectedVehicle = selected;
      _leftParkingActive = _selectedVehicle!.isParked;
      changed = true;
      selectedVehicleChanged = true;
    }

    if (lastSelectedVehicleId != _selectedVehicle?.id) {
      lastSelectedVehicleId = _selectedVehicle?.id;
      selectedVehicleChanged = true;
      currentZoom = 18.2;
    }

    final bool shouldAnimateMarkers = _prepareMarkerAnimations();
    if (shouldAnimateMarkers) {
      _startLiveMarkerAnimation();
    }
    if (areIconsLoaded) buildMarkers();

    if (_vehicles.isNotEmpty && areIconsLoaded) {
      _startLiveMarkerAnimation();
    }

    if (selectedVehicleChanged || changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }

    if (mapController != null) {
      if (selectedVehicleChanged) {
        // CHANGED — don't yank the camera to the single-vehicle target
        // while the user is viewing the fleet.
        if (!_isFleetFilterMode) {
          animateToSelectedVehicle();
        }
      }
    }

    if (parkingGuard.isParkingLockActive && _selectedVehicle != null) {
      parkingGuard.checkBreach(_selectedVehicle!);
    }

    // Feature 1: refresh vehicle → tapped-point route using the same fresh
    // vehicle GPS updates that drive the live map markers.
    _maybeRefreshVehicleRoute();
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double r = 6371000;
    final double dLat = _rad(lat2 - lat1);
    final double dLon = _rad(lon2 - lon1);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  double _rad(double deg) => deg * math.pi / 180.0;

  void selectVehicle(DeviceModel vehicle) {
    // NEW — tapping a chip always cleanly returns to single-vehicle mode,
    // even if the user was previously viewing a fleet filter.
    exitFleetFilterMode();

    _selectedVehicle = vehicle;
    _leftParkingActive = vehicle.isParked;
    _rightPersonActive = true;
    _lastFollowTarget = null;

    lastSelectedVehicleId = vehicle.id;
    currentZoom = 18.2;

    _updateStatusDurationState(vehicle);
    _startDurationTicker();

    buildMarkers();
    notifyListeners();

    Future.delayed(
      const Duration(milliseconds: 300),
      () {
        animateToSelectedVehicle();
      },
    );
  }

  void clearSelection() {
    _selectedVehicle = null;
    _updateStatusDurationState(null);
    _stopDurationTicker();
    buildMarkers();
    notifyListeners();
  }

  void animateToSelectedVehicle() {
    final vehicle = _selectedVehicle;
    if (vehicle == null) return;

    final int id = vehicle.id ?? 0;
    final LatLng position =
        _animatedPositions[id] ?? _getCoordinatesForVehicle(vehicle);

    if (_selectedMapProvider == MapProviderType.osm) {
      osmCameraController?.animateTo(_toOsm(position), currentZoom);
      return;
    }

    final controller = mapController;
    if (controller == null) return;

    isProgrammaticMove = true;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position,
          zoom: currentZoom,
          bearing: 0.0,
          tilt: is2DMode ? 0.0 : 45.0,
        ),
      ),
    );
  }

  Future<void> flattenCamera() async {
    if (_selectedMapProvider == MapProviderType.osm) {
      // OSM tiles have no tilt/3D concept — "flatten" just means recenter.
      final osmController = osmCameraController;
      if (osmController == null) return;
      final LatLng target = _selectedVehicle != null
          ? _getCoordinatesForVehicle(_selectedVehicle!)
          : LatLng(osmController.currentCenter.latitude, osmController.currentCenter.longitude);
      await osmController.animateTo(_toOsm(target), currentZoom);
      return;
    }

    final controller = mapController;
    if (controller == null) return;
    try {
      final LatLng target = _selectedVehicle != null
          ? _getCoordinatesForVehicle(_selectedVehicle!)
          : await controller.getVisibleRegion().then((bounds) => LatLng(
                (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
                (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
              ));
      final double heading = _selectedVehicle?.id != null
          ? (_animatedAngles[_selectedVehicle!.id!] ??
              _normalizeHeading(_selectedVehicle?.deviceData?.angle ?? 0.0))
          : 0.0;
      isProgrammaticMove = true;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: currentZoom,
            tilt: 0.0,
            bearing: 0.0,
          ),
        ),
      );
    } catch (e) {
      log('Error flattening camera: $e');
    }
  }

  Future<void> restore3DCamera() async {
    if (_selectedMapProvider == MapProviderType.osm) {
      final osmController = osmCameraController;
      if (osmController == null) return;
      await osmController.animateTo(osmController.currentCenter, currentZoom);
      return;
    }

    final controller = mapController;
    if (controller == null) return;
    try {
      final LatLngBounds bounds = await controller.getVisibleRegion();
      final LatLng center = LatLng(
        (bounds.northeast.latitude + bounds.southwest.latitude) / 2,
        (bounds.northeast.longitude + bounds.southwest.longitude) / 2,
      );
      isProgrammaticMove = true;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: center,
            zoom: currentZoom,
            tilt: is2DMode ? 0.0 : 45.0,
            bearing: 0.0,
          ),
        ),
      );
    } catch (e) {
      log('Error restoring 3D camera: $e');
    }
  }

  Future<void> toggleLeftLock(BuildContext context) async {
    final vehicle = _selectedVehicle;
    if (vehicle == null) {
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return;
    }
    await toggleDeviceLockState(context, vehicle);
  }

  Future<void> toggleDeviceLockState(
      BuildContext context, DeviceModel device) async {
    await sendDirectLockUnlock(context, device, !device.isLocked);
  }

  static const Duration _engineConfirmationTimeout = Duration(seconds: 90);
  static const Duration _engineConfirmationPollInterval =
      Duration(milliseconds: 2000);

  Future<bool> sendDirectLockUnlock(
      BuildContext context, DeviceModel device, bool targetLock) async {
    if (_isSendingCommand || _isConfirmingCommand) return false;

    final String commandLabel = targetLock ? 'Engine Kill' : 'Engine Resume';

    log('Engine command started');
    log('Command type: ${targetLock ? 'KILL' : 'RESUME'}');
    log('Device ID: ${device.id}');

    if (targetLock) {
      _isLocking = true;
    } else {
      _isUnlocking = true;
    }
    _isSendingCommand = true;
    notifyListeners();

    try {
      final type = targetLock ? 'engineStop' : 'engineResume';
      log('API request sent');

      final bool queued =
          await VehicleService.instance.sendGprsCommand(device.id ?? 0, type);

      if (!queued) {
        log('Engine command failed');
        log('Command type: ${targetLock ? 'KILL' : 'RESUME'}');
        log('Reason: rejected by backend');
        log('Device ID: ${device.id}');
        AppSnackbar.error(
          context,
          '$commandLabel command failed. The vehicle did not confirm the command.',
        );
        return false;
      }

      log('Waiting for confirmation');
      _isConfirmingCommand = true;
      _startConfirmationCountdown();
      notifyListeners();

      // Check the device's `blocked` XML tag (isLocked) for confirmation
      // rather than the composite `isEngineOn` signal, which lags behind
      // because it also factors in speed and online status.
      final bool confirmed =
          await _waitForEngineConfirmation(device.id ?? 0, targetLock);

      if (confirmed) {
        log('Device confirmation received');
        log('Engine state: ${targetLock ? 'KILLED' : 'RESUMED'}');
        log('Command successful');
        AppSnackbar.success(
          context,
          targetLock
              ? 'Engine Kill command executed successfully. Engine has been immobilized.'
              : 'Engine Resume command executed successfully. Engine has been resumed.',
        );
        return true;
      } else {
        log('Engine command failed');
        log('Command type: ${targetLock ? 'KILL' : 'RESUME'}');
        log('Reason: timeout');
        log('Device ID: ${device.id}');
        AppSnackbar.error(
          context,
          '$commandLabel command timed out. The vehicle did not respond within the expected time.',
        );
        return false;
      }
    } catch (e) {
      log('Engine command failed');
      log('Command type: ${targetLock ? 'KILL' : 'RESUME'}');
      log('Reason: exception - $e');
      log('Device ID: ${device.id}');
      AppSnackbar.error(context, '$commandLabel command failed. $e');
      return false;
    } finally {
      _isSendingCommand = false;
      _isConfirmingCommand = false;
      _stopConfirmationCountdown();
      _isLocking = false;
      _isUnlocking = false;
      notifyListeners();
    }
  }

  /// Polls the device's live state until it reports [targetLocked].
  ///
  /// The device's own `blocked` telemetry tag (surfaced as `isLocked`) is the
  /// only trustworthy source for the immobiliser state — `engine_status` is
  /// GPS-movement derived (`detect_engine = gps`) so it never reflects an
  /// engine-stop command. Instead of waiting on the ambient refresh timer, this
  /// pulls the device list straight from the API on every tick, so confirmation
  /// still works even if that polling is paused while a screen is pushed on top
  /// of the map.
  Future<bool> _waitForEngineConfirmation(
    int deviceId,
    bool targetLocked, {
    Duration timeout = _engineConfirmationTimeout,
  }) async {
    final DateTime deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_deviceReportsLock(deviceId, targetLocked)) return true;

      try {
        final List<DeviceModel> fresh =
            await VehicleService.instance.getDevices();
        _mergeFreshDevices(fresh);
        if (_deviceReportsLock(deviceId, targetLocked)) return true;
      } catch (e) {
        log('Engine confirmation refresh failed: $e');
      }

      await Future.delayed(_engineConfirmationPollInterval);
    }
    return false;
  }

  /// True when the tracked device currently reports [targetLocked].
  bool _deviceReportsLock(int deviceId, bool targetLocked) {
    final int idx = _vehicles.indexWhere((v) => v.id == deviceId);
    if (idx == -1) return false;
    if (_vehicles[idx].isLocked != targetLocked) return false;
    if (_selectedVehicle?.id == deviceId) {
      _selectedVehicle = _vehicles[idx];
    }
    return true;
  }

  /// Merges a freshly fetched device list into the tracked list without
  /// disturbing selection, markers or map animation state.
  void _mergeFreshDevices(List<DeviceModel> fresh) {
    for (final DeviceModel d in fresh) {
      final int idx = _vehicles.indexWhere((v) => v.id == d.id);
      if (idx != -1) {
        _vehicles[idx] = d;
      }
    }
    final selectedId = _selectedVehicle?.id;
    if (selectedId != null) {
      final int idx = _vehicles.indexWhere((v) => v.id == selectedId);
      if (idx != -1) {
        _selectedVehicle = _vehicles[idx];
      }
    }
  }

  void toggleLeftPlay() {
    _leftPlayActive = !_leftPlayActive;
    notifyListeners();
  }

  void toggleLeftChart() {
    _leftChartActive = !_leftChartActive;
    notifyListeners();
  }

  void toggleLeftInfo() {
    _leftInfoActive = !_leftInfoActive;
    notifyListeners();
  }

  void toggleLeftParking() {
    _leftParkingActive = !_leftParkingActive;
    notifyListeners();
  }

  Future<bool> toggleParkingMode(BuildContext context) async {
    final vehicle = _selectedVehicle;
    if (vehicle == null) {
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return false;
    }

    final bool currentlyParked = vehicle.isParked;
    final bool targetPark = !currentlyParked;

    final double lat = vehicle.deviceData?.lat ?? 0.0;
    final double lng = vehicle.deviceData?.lng ?? 0.0;

    final Map<String, dynamic> newAttributes =
        Map<String, dynamic>.from(vehicle.attributes);
    if (targetPark) {
      newAttributes['parked'] = 1;
      newAttributes['parked_lat'] = lat;
      newAttributes['parked_lng'] = lng;
    } else {
      newAttributes['parked'] = 0;
    }

    try {
      final success = await VehicleService.instance.editDevice(
        vehicle: vehicle,
        attributes: newAttributes,
      );

      if (success) {
        final updatedVehicle = vehicle.copyWith(
          attributes: newAttributes,
        );
        _selectedVehicle = updatedVehicle;

        final idx = _vehicles.indexWhere((v) => v.id == vehicle.id);
        if (idx != -1) {
          _vehicles[idx] = updatedVehicle;
        }
        _leftParkingActive = targetPark;
        notifyListeners();

        AppSnackbar.success(
          context,
          targetPark ? 'Parking Mode Enabled' : 'Parking Mode Disabled',
        );
        return true;
      } else {
        AppSnackbar.error(context, 'Failed to update parking mode.');
        return false;
      }
    } catch (e) {
      log('Error toggling parking mode: $e');
      AppSnackbar.error(context, 'Error updating parking: $e');
      return false;
    }
  }

  Future<bool> updateVehicleIcon(BuildContext context, String iconType) async {
    final vehicle = _selectedVehicle;
    if (vehicle == null) {
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return false;
    }

    if (vehicle.id != null) {
      await SharedPreferenceService.instance
          .saveVehicleIcon(vehicle.id!, iconType);
    }

    final Map<String, dynamic> newAttributes =
        Map<String, dynamic>.from(vehicle.attributes);
    newAttributes['selected_icon'] = iconType;
    final updatedVehicle = vehicle.copyWith(
      category: iconType,
      attributes: newAttributes,
    );
    _selectedVehicle = updatedVehicle;
    final idx = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (idx != -1) {
      _vehicles[idx] = updatedVehicle;
    }
    notifyListeners();

    AppSnackbar.success(context, 'Updating vehicle icon...');

    try {
      final success = await VehicleService.instance.editDevice(
        vehicle: vehicle,
        attributes: newAttributes,
        category: iconType,
      );

      if (success) {
        AppSnackbar.success(context, 'Vehicle icon updated successfully');
        return true;
      } else {
        AppSnackbar.error(context, 'Failed to update vehicle icon on server.');
        return false;
      }
    } catch (e) {
      log('Error updating vehicle icon: $e');
      AppSnackbar.error(context, 'Error updating vehicle icon: $e');
      return false;
    }
  }

  Future<void> updateFuelAverage(
      int deviceId, double avg, String fuelType) async {
    await SharedPreferenceService.instance.saveFuelAverage(deviceId, avg);
    await SharedPreferenceService.instance.saveFuelType(deviceId, fuelType);

    if (_selectedVehicle?.id == deviceId) {
      _selectedVehicle = _selectedVehicle?.copyWith();
    }

    for (int i = 0; i < _vehicles.length; i++) {
      if (_vehicles[i].id == deviceId) {
        _vehicles[i] = _vehicles[i].copyWith();
      }
    }
    notifyListeners();
  }

  void toggleRightLayers() {
    _rightLayersActive = !_rightLayersActive;
    notifyListeners();
  }

  void cycleMapType() {
    switch (_mapType) {
      case MapType.terrain:
        _mapType = MapType.satellite;
        break;
      case MapType.satellite:
        _mapType = MapType.hybrid;
        break;
      default:
        _mapType = MapType.terrain;
        break;
    }
    notifyListeners();
  }

  void setMapType(MapType type, {bool is2D = true}) {
    _selectedMapProvider = MapProviderType.google;
    _is2DMode = is2D;
    _mapType = type;
    notifyListeners();
    if (_selectedVehicle != null) {
      animateToSelectedVehicle();
    } else {
      restore3DCamera();
    }
  }

  void set2DMode() {
    _selectedMapProvider = MapProviderType.google;
    _is2DMode = true;
    _mapType = MapType.normal;
    notifyListeners();
    if (_selectedVehicle != null) {
      animateToSelectedVehicle();
    } else {
      onFlattenCamera?.call();
    }
  }

  void toggleRightTraffic() {
    _rightTrafficActive = !_rightTrafficActive;
    log('⚡ [LocationProvider] Traffic Toggled: $_rightTrafficActive');
    notifyListeners();
  }

  void toggleRightDirections() {
    _rightDirectionsActive = !_rightDirectionsActive;
    notifyListeners();
  }

  void toggleRightPerson() {
    _rightPersonActive = !_rightPersonActive;
    notifyListeners();
  }

  void toggleRightShare() {
    _rightShareActive = !_rightShareActive;
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    _searchQuery = '';
    notifyListeners();
  }

  // ══════════════════════════════════════════════════════════════════════
  // FEATURE 1: Tap Map selection mode
  // ══════════════════════════════════════════════════════════════════════

  bool _isTapMapMode = false;
  bool get isTapMapMode => _isTapMapMode;

  LatLng? _tapMapSelectedLocation;
  LatLng? get tapMapSelectedLocation => _tapMapSelectedLocation;

  // Distinguishes "tap map to share this point" from "tap map to set it as
  // my route destination" so the confirm button in CustomMap's overlay
  // knows which flow to continue into.
  TapMapPurpose _tapMapPurpose = TapMapPurpose.shareLocation;
  TapMapPurpose get tapMapPurpose => _tapMapPurpose;

  void enterTapMapSelectionMode({
    TapMapPurpose purpose = TapMapPurpose.shareLocation,
  }) {
    _isTapMapMode = true;
    _tapMapPurpose = purpose;
    _tapMapSelectedLocation = currentMapCenter ??
        (_selectedVehicle != null
            ? _getCoordinatesForVehicle(_selectedVehicle!)
            : null);
    notifyListeners();
  }

  void exitTapMapSelectionMode() {
    _isTapMapMode = false;
    notifyListeners();
  }

  /// Called while the user drags the map in the old center-pin selection flow.
  void updateTapMapCenter(LatLng center) {
    _tapMapSelectedLocation = center;
  }

  /// Called when the user directly taps a point on the map.
  /// Unlike the camera-center flow, this immediately selects the tapped point.
  void setTapMapLocation(LatLng location) {
    if (!_isTapMapMode) return;
    _tapMapSelectedLocation = location;
    notifyListeners();
  }

  /// Called from CustomMap's existing onCameraIdle.
  void refreshTapMapCenterLabel() {
    if (_isTapMapMode) notifyListeners();
  }

  LatLng? confirmTapMapSelection() {
    final LatLng? result = _tapMapSelectedLocation;
    exitTapMapSelectionMode();
    return result;
  }

  // ══════════════════════════════════════════════════════════════════════
  // FEATURE 3: Phone location → Vehicle route
  // FEATURE 1 ETA route: Vehicle location → tapped destination
  // ══════════════════════════════════════════════════════════════════════

  StreamSubscription<Position>? _phoneLocationSubscription;

  LatLng? _phoneLocation;
  LatLng? get phoneLocation => _phoneLocation;

  List<LatLng> _routePolylinePoints = [];
  List<LatLng> get routePolylinePoints => _routePolylinePoints;

  String? _routeDistanceText;
  String? get routeDistanceText => _routeDistanceText;

  String? _routeDurationText;
  String? get routeDurationText => _routeDurationText;

  String? _routeError;
  String? get routeError => _routeError;

  bool _isRouteActive = false;
  bool get isRouteActive => _isRouteActive;

  bool _isFetchingRoute = false;
  bool get isFetchingRoute => _isFetchingRoute;

  // True only for the Tap Map ETA flow. In this mode the vehicle is the
  // origin and the tapped point is the destination.
  bool _isVehicleToPointRoute = false;

  DateTime? _lastRouteFetchTime;
  LatLng? _lastRouteFetchOrigin;

  // Phone → vehicle route remains conservative because phone GPS is noisy.
  static const Duration _phoneRouteRefetchMinInterval =
      Duration(seconds: 8);
  static const double _phoneRouteRefetchMinDistanceMeters = 40.0;

  // Vehicle → tapped point route follows the vehicle polling cycle.
  static const Duration _vehicleRouteRefetchMinInterval =
      Duration(seconds: 4);
  static const double _vehicleRouteRefetchMinDistanceMeters = 10.0;

  // When set, the route targets this fixed point instead of the selected
  // vehicle's live GPS. Used by the "Tap map" ETA-destination flow.
  LatLng? _customRouteDestination;

  // Dedicated Dio instance — Directions is a different host
  // (maps.googleapis.com) than ApiService's GPSWOX baseUrl.
  final Dio _directionsDio = Dio();

  Future<bool> _ensureLocationPermission(BuildContext context) async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      AppSnackbar.error(
          context, 'Please enable location services to see the route.');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        AppSnackbar.error(
          context,
          'Location permission is required to show the route to your vehicle.',
        );
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      AppSnackbar.error(
        context,
        'Location permission is permanently denied. Please enable it from app settings.',
      );
      await Geolocator.openAppSettings();
      return false;
    }

    return true;
  }

  /// Existing Feature 3: routes the phone to the selected vehicle.
  /// This path intentionally keeps using phone GPS and permissions.
  Future<bool> startPhoneToVehicleRoute(BuildContext context) async {
    final vehicle = _selectedVehicle;
    if (vehicle == null) {
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return false;
    }

    _isVehicleToPointRoute = false;
    _customRouteDestination = null;
    _routeError = null;

    return _beginRouteTracking(context);
  }

  /// Feature 1 ETA route:
  /// vehicle's real GPS position → the point selected on the map.
  ///
  /// This path DOES NOT request phone location permission and DOES NOT use
  /// Geolocator. The vehicle position comes from the existing device polling
  /// already used by this provider.
  Future<bool> startRouteToPoint(
    BuildContext context,
    LatLng destination,
  ) async {
    final vehicle = _selectedVehicle;
    if (vehicle == null) {
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return false;
    }

    final LatLng origin = _getCoordinatesForVehicle(vehicle);
    final bool hasValidOrigin =
        origin.latitude != 0.0 && origin.longitude != 0.0;

    if (!hasValidOrigin) {
      AppSnackbar.error(
        context,
        'The selected vehicle does not have a valid GPS position yet.',
      );
      return false;
    }

    _phoneLocationSubscription?.cancel();
    _phoneLocationSubscription = null;

    _isVehicleToPointRoute = true;
    _customRouteDestination = destination;
    _lastRouteFetchOrigin = null;
    _lastRouteFetchTime = null;
    _routeError = null;
    _isRouteActive = true;
    notifyListeners();

    await _refreshRoute();
    return _routeError == null;
  }

  /// Converts a typed address into coordinates and starts the same vehicle
  /// to destination route used by the tap-map flow.
  Future<bool> startRouteToAddress(
    BuildContext context,
    String address,
  ) async {
    final String query = address.trim();
    if (query.isEmpty) {
      AppSnackbar.error(context, 'Please enter a destination address.');
      return false;
    }

    try {
      final List<geocoding.Location> locations =
          await geocoding.locationFromAddress(query);
      if (locations.isEmpty) {
        AppSnackbar.error(context, 'Could not find that address.');
        return false;
      }

      final geocoding.Location location = locations.first;
      return startRouteToPoint(
        context,
        LatLng(location.latitude, location.longitude),
      );
    } catch (e) {
      log('Address geocoding failed: $e');
      AppSnackbar.error(context, 'Could not find that address.');
      return false;
    }
  }

  /// Existing phone-GPS route setup used only by startPhoneToVehicleRoute().
  Future<bool> _beginRouteTracking(BuildContext context) async {
    final bool hasPermission = await _ensureLocationPermission(context);
    if (!hasPermission) return false;

    try {
      final Position initialPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _phoneLocation =
          LatLng(initialPosition.latitude, initialPosition.longitude);

      _isVehicleToPointRoute = false;
      _routeError = null;
      _isRouteActive = true;
      notifyListeners();

      await _refreshRoute();

      _phoneLocationSubscription?.cancel();
      _phoneLocationSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 15,
        ),
      ).listen((Position position) {
        _phoneLocation = LatLng(position.latitude, position.longitude);
        notifyListeners();
        _maybeRefreshRoute();
      });

      return true;
    } catch (e) {
      log('Error starting route tracking: $e');
      AppSnackbar.error(context, 'Could not get your current location.');
      _isRouteActive = false;
      notifyListeners();
      return false;
    }
  }

  void stopPhoneToVehicleRoute() {
    _phoneLocationSubscription?.cancel();
    _phoneLocationSubscription = null;

    _isRouteActive = false;
    _isVehicleToPointRoute = false;
    _routePolylinePoints = [];
    _routeDistanceText = null;
    _routeDurationText = null;
    _routeError = null;
    _lastRouteFetchOrigin = null;
    _lastRouteFetchTime = null;
    _customRouteDestination = null;
    notifyListeners();
  }

  /// Called by phone GPS updates for the existing phone → vehicle route.
  void _maybeRefreshRoute() {
    if (!_isRouteActive || _isVehicleToPointRoute || _phoneLocation == null) {
      return;
    }

    final DateTime now = DateTime.now();
    final bool timeElapsed = _lastRouteFetchTime == null ||
        now.difference(_lastRouteFetchTime!) >=
            _phoneRouteRefetchMinInterval;

    final bool movedEnough = _lastRouteFetchOrigin == null ||
        _calculateDistance(
              _lastRouteFetchOrigin!.latitude,
              _lastRouteFetchOrigin!.longitude,
              _phoneLocation!.latitude,
              _phoneLocation!.longitude,
            ) >=
            _phoneRouteRefetchMinDistanceMeters;

    if (timeElapsed && movedEnough) {
      _refreshRoute();
    }
  }

  /// Called from updateDevices(), which already receives the vehicle's fresh
  /// GPS data from the normal ~4 second device polling cycle.
  void _maybeRefreshVehicleRoute() {
    if (!_isRouteActive ||
        !_isVehicleToPointRoute ||
        _selectedVehicle == null ||
        _customRouteDestination == null ||
        _isFetchingRoute) {
      return;
    }

    final LatLng origin = _getCoordinatesForVehicle(_selectedVehicle!);
    if (origin.latitude == 0.0 || origin.longitude == 0.0) return;

    final DateTime now = DateTime.now();
    final bool timeElapsed = _lastRouteFetchTime == null ||
        now.difference(_lastRouteFetchTime!) >=
            _vehicleRouteRefetchMinInterval;

    final bool movedEnough = _lastRouteFetchOrigin == null ||
        _calculateDistance(
              _lastRouteFetchOrigin!.latitude,
              _lastRouteFetchOrigin!.longitude,
              origin.latitude,
              origin.longitude,
            ) >=
            _vehicleRouteRefetchMinDistanceMeters;

    if (timeElapsed && movedEnough) {
      _refreshRoute();
    }
  }

  Future<void> _refreshRoute() async {
    final vehicle = _selectedVehicle;
    if (vehicle == null || _isFetchingRoute) return;

    final LatLng? vehicleOrigin = _isVehicleToPointRoute
        ? _getCoordinatesForVehicle(vehicle)
        : null;

    final LatLng? origin =
        _isVehicleToPointRoute ? vehicleOrigin : _phoneLocation;

    if (origin == null ||
        origin.latitude == 0.0 ||
        origin.longitude == 0.0) {
      return;
    }

    // For the ETA destination flow this is the tapped map point.
    // For the existing phone → vehicle flow it is the vehicle's live point.
    final LatLng destination =
        _customRouteDestination ?? _getCoordinatesForVehicle(vehicle);

    _isFetchingRoute = true;
    _lastRouteFetchTime = DateTime.now();
    _lastRouteFetchOrigin = origin;
    _routeError = null;
    notifyListeners();

    if (_selectedMapProvider == MapProviderType.osm) {
      await _refreshRouteViaOsrm(origin: origin, destination: destination);
      return;
    }

    try {
      final response = await _directionsDio.get(
        ApiConstants.directionsBaseUrl,
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          'mode': 'driving',
          'key': ApiConstants.googleMapsApiKey,
        },
      );

      final dynamic data = response.data;
      final String status =
          data is Map ? (data['status']?.toString() ?? 'UNKNOWN') : 'INVALID_RESPONSE';
      final String? apiError =
          data is Map ? data['error_message']?.toString() : null;

      if (status == 'OK') {
        final List routes = data['routes'] as List? ?? const [];

        if (routes.isEmpty) {
          _routeError = 'Directions API returned OK but no route was found.';
          _routePolylinePoints = [];
          _routeDistanceText = null;
          _routeDurationText = null;
          log(_routeError!);
          notifyListeners();
          return;
        }

        final route = routes.first;
        final String? overviewPolyline =
            route['overview_polyline']?['points'] as String?;
        final List? legs = route['legs'] as List?;

        if (overviewPolyline != null && overviewPolyline.isNotEmpty) {
          _routePolylinePoints = _decodePolyline(overviewPolyline);
        } else {
          _routePolylinePoints = [];
        }

        if (legs != null && legs.isNotEmpty) {
          final leg = legs.first;
          _routeDistanceText = leg['distance']?['text']?.toString();
          _routeDurationText = leg['duration']?['text']?.toString();
        }

        notifyListeners();
      } else {
        _routeError = apiError == null || apiError.isEmpty
            ? 'Directions API error: $status'
            : 'Directions API error: $status — $apiError';

        log(_routeError!);
        _routePolylinePoints = [];
        _routeDistanceText = null;
        _routeDurationText = null;
        notifyListeners();
      }
    } on DioException catch (e) {
      final dynamic responseData = e.response?.data;
      final String? apiStatus = responseData is Map
          ? responseData['status']?.toString()
          : null;
      final String? apiError = responseData is Map
          ? responseData['error_message']?.toString()
          : null;

      _routeError = apiStatus != null
          ? (apiError == null || apiError.isEmpty
              ? 'Directions API error: $apiStatus'
              : 'Directions API error: $apiStatus — $apiError')
          : 'Directions request failed: ${e.message ?? e.toString()}';

      log('$_routeError');
      notifyListeners();
    } catch (e) {
      _routeError = 'Error fetching directions: $e';
      log(_routeError!);
      notifyListeners();
    } finally {
      _isFetchingRoute = false;
      notifyListeners();
    }
  }

  /// OSM routing branch of _refreshRoute(). Delegates the actual network
  /// call to OsmRoutingService (kept separate from this provider per the
  /// architecture plan) and copies the result into the same
  /// _routePolylinePoints/_routeDistanceText/_routeDurationText/_routeError
  /// fields the Google branch and CustomMap's UI already use — so nothing
  /// downstream needs to know which provider served the route.
  Future<void> _refreshRouteViaOsrm({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final result = await OsmRoutingService.instance.getRoute(
        origin: origin,
        destination: destination,
      );

      if (result.hasError) {
        _routeError = result.error;
        _routePolylinePoints = [];
        _routeDistanceText = null;
        _routeDurationText = null;
        log(result.error!);
      } else {
        _routePolylinePoints = result.points;
        _routeDistanceText = result.distanceText;
        _routeDurationText = result.durationText;
      }
      notifyListeners();
    } catch (e) {
      _routeError = 'Error fetching OSRM route: $e';
      log(_routeError!);
      notifyListeners();
    } finally {
      _isFetchingRoute = false;
      notifyListeners();
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    final List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  @override
  void dispose() {
    searchController.dispose();
    selectorScrollController.dispose();
    _silentUpdateTimer?.cancel();
    _liveMarkerTimer?.cancel();
    _confirmationCountdownTimer?.cancel();
    _phoneLocationSubscription?.cancel();
    osmCameraController?.dispose();
    markerListenable.dispose();
    onZoomIn = null;
    onZoomOut = null;
    onRecenter = null;
    onFlattenCamera = null;
    super.dispose();
  }
}