import 'dart:async';
import 'dart:developer';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/constants/app_formatter.dart';
import 'package:track_master/models/playback/playback_map_frame.dart';
import 'package:track_master/models/playback/playback_route_data.dart';
import 'package:track_master/models/playback/playback_route_point.dart';
import 'package:track_master/models/playback/playback_segment.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/playback_service.dart';

/// Manages ALL state for the Playback feature.
///
/// Architecture rules enforced:
///  - ALL business logic is here — zero logic in UI.
///  - ALL controllers (timer) are owned and disposed here.
///  - Car icon asset is loaded and exposed here so UI never calls rootBundle.
///  - UI layer only reads getters and calls action methods.
class PlaybackProvider extends ChangeNotifier {
  // ─── Address Geocoding Cache & State ──────────────────────────────────────
  final Map<String, String> _playbackAddressCache = {};
  String _currentAddressLabel = '--';
  DateTime _lastGeocodeTime = DateTime.fromMillisecondsSinceEpoch(0);
  bool _isGeocoding = false;
  Timer? _seekGeocodeTimer;

  // ─── Car Icon State (moved from UI) ───────────────────────────────────────

  int? _loadedIconWidth;
  BitmapDescriptor? _carIcon;
  BitmapDescriptor? get carIcon => _carIcon;
  BitmapDescriptor? _startIcon;
  BitmapDescriptor? get startIcon => _startIcon;
  BitmapDescriptor? _endIcon;
  BitmapDescriptor? get endIcon => _endIcon;
  BitmapDescriptor? _stopIcon;
  Set<Marker> _stopMarkers = <Marker>{};
  List<_StopWindow> _stopWindows = const [];
  final Map<int, DateTime?> _pointTimeCache = {};

  final ValueNotifier<PlaybackMapFrame> mapFrameListenable =
      ValueNotifier<PlaybackMapFrame>(PlaybackMapFrame.empty);

  /// Marker set updated at the same cadence as mapFrameListenable (~30 fps).
  /// PlaybackMap uses a ValueListenableBuilder on this — no Consumer rebuild needed.
  final ValueNotifier<Set<Marker>> markerListenable =
      ValueNotifier<Set<Marker>>(<Marker>{});

  GoogleMapController? mapController;
  bool _boundsSet = false;

  bool _isFollowing = true;
  bool get isFollowing => _isFollowing;
  bool isProgrammaticMove = false;

  void setFollowing(bool val) {
    if (_isFollowing != val) {
      _isFollowing = val;
      notifyListeners();
    }
  }

  /// Zoom the map in by one level.
  void zoomIn() {
    mapController?.animateCamera(CameraUpdate.zoomIn());
  }

  /// Zoom the map out by one level.
  void zoomOut() {
    mapController?.animateCamera(CameraUpdate.zoomOut());
  }

  PlaybackProvider() {
    loadMapIcons();
  }

  Future<void> loadMapIcons() async {
    await Future.wait([
      loadCarIcon(24), // car2 default: 24 px — same as live screen
      _loadRoutePins(18),
    ]);
  }

  String? _loadedIconPath;

  Future<void> loadCarIcon(int targetWidth, {int? deviceId}) async {
    String iconPath = 'assets/Images/car2.png';
    // Icon sizes match the live screen exactly:
    //   car2       → 24 px (passed via targetWidth)
    //   revo       → 52 px
    //   bike/truck/arrow → 32 px
    int adjustedWidth = targetWidth;
    if (deviceId != null) {
      final local = SharedPreferenceService.instance.getVehicleIcon(deviceId);
      if (local != null && local.isNotEmpty) {
        final lower = local.toLowerCase();
        if (lower == 'revo') {
          iconPath = 'assets/Images/revo.png';
          adjustedWidth = 52;
        } else if (lower == 'bike' || lower == 'motorcycle') {
          iconPath = 'assets/icons/vehicles/bike.png';
          adjustedWidth = 32;
        } else if (lower == 'truck') {
          iconPath = 'assets/icons/vehicles/truck.png';
          adjustedWidth = 32;
        } else if (lower == 'arrow') {
          iconPath = 'assets/icons/bottom/arrow.png';
          adjustedWidth = 32;
        }
      }
    }

    if (_loadedIconWidth == adjustedWidth &&
        _carIcon != null &&
        _loadedIconPath == iconPath) return;

    try {
      final ByteData data = await rootBundle.load(iconPath);
      final ui.Codec codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: adjustedWidth,
      );
      final ui.FrameInfo fi = await codec.getNextFrame();
      final ByteData? pngBytes =
          await fi.image.toByteData(format: ui.ImageByteFormat.png);
      if (pngBytes != null) {
        _carIcon = BitmapDescriptor.bytes(pngBytes.buffer.asUint8List());
        _loadedIconWidth = adjustedWidth;
        _loadedIconPath = iconPath;
        _refreshMarkerListenable(); // update marker layer without full rebuild
        notifyListeners();
      }
    } catch (e) {
      log('PlaybackProvider: failed to load car icon: $e');
    }
  }

  Future<void> _loadRoutePins(int targetWidth) async {
    if (_startIcon != null && _endIcon != null && _stopIcon != null) return;
    try {
      _startIcon ??=
          await _createPin('S', AppColors.klightGreenColor, targetWidth);
      _endIcon ??= await _createPin('E', AppColors.kPrimary, targetWidth);
      _stopIcon ??= await _createPin('P', AppColors.kborderGrey, targetWidth);
      _buildStopMarkers();
      _refreshMarkerListenable(); // update marker layer without full rebuild
      notifyListeners();
    } catch (e) {
      log('PlaybackProvider: failed to load route pins: $e');
    }
  }

  Future<BitmapDescriptor> _createPin(
    String label,
    Color color,
    int size,
  ) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final double radius = size / 2.2;
    final double center = size / 2;

    final Paint shadowPaint = Paint()
      ..color = AppColors.kBlack.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(center, center + 1), radius, shadowPaint);

    canvas.drawCircle(Offset(center, center), radius, Paint()..color = color);
    canvas.drawCircle(
      Offset(center, center),
      radius - 3,
      Paint()..color = AppColors.kWhite,
    );

    final TextPainter textPainter =
        TextPainter(textDirection: ui.TextDirection.ltr)
          ..text = TextSpan(
            text: label,
            style: TextStyle(
              fontSize: radius * 1.1,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          )
          ..layout();
    textPainter.paint(
      canvas,
      Offset(center - textPainter.width / 2, center - textPainter.height / 2),
    );

    final ui.Image image = await recorder.endRecording().toImage(size, size);
    final ByteData? data =
        await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) return BitmapDescriptor.defaultMarker;
    return BitmapDescriptor.bytes(data.buffer.asUint8List());
  }

  // ─── Route State ──────────────────────────────────────────────────────────

  DateTime _selectedDate = DateTime.now();
  DateTime get selectedDate => _selectedDate;

  TimeOfDay _selectedTime = TimeOfDay.now();
  TimeOfDay get selectedTime => _selectedTime;

  /// Filter pill index:
  ///  0 = Today, 1 = Yesterday, 2 = Last Hours, 3 = Before 2 days, 4 = Last 7 Days, -1 = Custom
  int _filterIndex = 0;
  int get filterIndex => _filterIndex;

  /// The index of the selected day tab in the date row (0 = today).
  int _selectedDateIndex = 0;
  int get selectedDateIndex => _selectedDateIndex;

  void selectDateIndex(int index) {
    _selectedDateIndex = index;
    notifyListeners();
  }

  /// Select a filter pill and load the corresponding route.
  void selectFilter(int index, int deviceId) {
    _filterIndex = index;
    final DateTime now = DateTime.now();
    DateTime date;
    switch (index) {
      case 0:
        date = now;
        break;
      case 1:
        date = now.subtract(const Duration(days: 1));
        break;
      case 2:
        // Last Hours → same day, one hour back
        date = now;
        break;
      case 3:
        date = now.subtract(const Duration(days: 2));
        break;
      case 4:
        date = now.subtract(const Duration(days: 7));
        break;
      default:
        date = now;
    }
    _selectedDate = date;
    notifyListeners();
    loadRoute(deviceId, date);
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  PlaybackRouteData _routeData = PlaybackRouteData.empty;
  PlaybackRouteData get routeData => _routeData;

  // ─── Playback State ───────────────────────────────────────────────────────

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  double _currentProgress = 0.0;
  int get currentIndex {
    if (points.isEmpty) return 0;
    return _currentProgress.floor().clamp(0, points.length - 1).toInt();
  }

  /// Speeds available: 1×, 2×, 3×
  static const List<int> _speeds = [1, 2, 3];
  int _speedIndex = 0;
  int get playbackSpeed => _speeds[_speedIndex];
  String get playbackSpeedLabel => '${_speeds[_speedIndex]}×';

  Timer? _playbackTimer;
  int _lastTickMs = 0;
  int _lastUiNotifyMs = 0;

  static const int _playbackFrameMs = 33;
  static const double _basePointsPerSecond = 8.0;
  static const int _uiNotifyFrameMs = 180;

  // ─── Derived Getters ──────────────────────────────────────────────────────

  List<PlaybackRoutePoint> get points => _routeData.points;

  bool get hasData => points.isNotEmpty;

  /// 0.0 – 1.0 fraction for the seek slider.
  double get currentFraction {
    if (points.length < 2) return 0.0;
    return _currentProgress / (points.length - 1).toDouble();
  }

  /// The GPS point currently being shown on the map.
  PlaybackRoutePoint? get currentPoint =>
      points.isNotEmpty ? points[currentIndex] : null;

  /// LatLng for the animated marker.
  LatLng? get currentLatLng {
    return mapFrameListenable.value.position;
  }

  /// Current speed label (km/h) from live GPS data point.
  String get currentSpeedKmh {
    final p = currentPoint;
    if (p == null) return '0';
    return p.speed.toStringAsFixed(0);
  }

  /// Formatted HH:mm:ss label for the current GPS point time.
  String get currentTimeLabel {
    final p = currentPoint;
    if (p == null) return '--:--:--';
    return _formatTime(p.time);
  }

  /// Formatted date label for the selected date (dd-MM-yyyy).
  String get selectedDateLabel =>
      DateFormat('dd-MM-yyyy').format(_selectedDate);

  /// Full "Playing: M/d/yyyy h:mm a" formatted label.
  String get selectedDateTimeLabel {
    final date = DateFormat('M/d/yyyy').format(_selectedDate);
    final hour =
        _selectedTime.hourOfPeriod == 0 ? 12 : _selectedTime.hourOfPeriod;
    final minute = _selectedTime.minute.toString().padLeft(2, '0');
    final period = _selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$date $hour:$minute $period';
  }

  // ─── Live time + stop awareness ───────────────────────────────────────────

  DateTime? _parseTime(String raw) {
    if (raw.isEmpty) return null;
    try {
      return AppFormatter.parseUtcToLocal(raw);
    } catch (_) {
      return null;
    }
  }

  DateTime? _pointTime(int index) => _pointTimeCache.putIfAbsent(
        index,
        () => _parseTime(points[index].time),
      );

  /// Real timestamp of the point the marker is on right now.
  DateTime? get currentPointTime =>
      points.isEmpty ? null : _pointTime(currentIndex);

  /// "Playing: 10/30/2026 3:37:12 PM" — follows the marker.
  String get playingTimeLabel {
    final t = currentPointTime;
    if (t == null) return selectedDateTimeLabel; // fallback
    return DateFormat('M/d/yyyy h:mm:ss a').format(t);
  }

  /// The stop the marker is currently inside, or null while moving.
  PlaybackSegment? get currentStopSegment {
    final t = currentPointTime;
    if (t == null) return null;
    for (final w in _stopWindows) {
      if (!t.isBefore(w.start) && !t.isAfter(w.end)) return w.segment;
    }
    return null;
  }

  /// "Stopped 3:00 PM – 3:25 PM · 25min" while inside a stop, else null.
  String? get currentStopLabel {
    final t = currentPointTime;
    if (t == null) return null;
    for (final w in _stopWindows) {
      if (!t.isBefore(w.start) && !t.isAfter(w.end)) {
        final f = DateFormat('h:mm a');
        return 'Stopped ${f.format(w.start)} – ${f.format(w.end)}'
            '${w.segment.duration.isEmpty ? '' : ' · ${w.segment.duration}'}';
      }
    }
    return null;
  }

  void _buildStopWindows() {
    final list = <_StopWindow>[];
    for (final s in _routeData.segments) {
      if (s.type != 'P' || s.isMarkerOnly || s.points.isEmpty) continue;
      final start = _parseTime(s.startTime);
      if (start == null) continue;
      var end = _parseTime(s.endTime);
      if (end == null || !end.isAfter(start)) {
        end = start.add(Duration(seconds: s.durationSeconds));
      }
      list.add(_StopWindow(s, start, end));
    }
    _stopWindows = list;
    if (list.isNotEmpty && points.isNotEmpty) {
      // Debug: confirm point times and stop times are in the same timezone.
      log('PlaybackProvider: first point=${points.first.time} '
          '| first stop start=${list.first.segment.startTime} '
          'end=${list.first.segment.endTime}');
    }
    _buildStopMarkers();
  }

  void _buildStopMarkers() {
    final f = DateFormat('h:mm a');
    _stopMarkers = <Marker>{
      for (int i = 0; i < _stopWindows.length; i++)
        Marker(
          markerId: MarkerId('stop_$i'),
          position: LatLng(
            _stopWindows[i].segment.points.first.lat,
            _stopWindows[i].segment.points.first.lng,
          ),
          icon: _stopIcon ??
              BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueOrange),
          anchor: const Offset(0.5, 0.5),
          infoWindow: InfoWindow(
            title:
                'Stopped ${f.format(_stopWindows[i].start)} – ${f.format(_stopWindows[i].end)}',
            snippet: _stopWindows[i].segment.duration,
          ),
        ),
    };
  }

  /// Current playback status label: "Stop" or "Moving".
  String get currentStatusLabel {
    final p = currentPoint;
    if (p == null) return 'Stop';
    if (currentStopSegment != null) return 'Stop';
    return p.speed > 2.0 ? 'Moving' : 'Stop';
  }

  /// Address of the current segment the vehicle is in during playback.
  String get currentAddressLabel => _currentAddressLabel;

  String _getSegmentAddress(PlaybackRoutePoint? currentPt) {
    if (points.isEmpty || currentPt == null) return '--';
    String lastKnownAddress = '--';
    for (final seg in _routeData.segments) {
      if (seg.address.isNotEmpty && seg.address != '--') {
        lastKnownAddress = seg.address;
      }
      final containsPoint = seg.points.any((p) =>
          identical(p, currentPt) ||
          (p.lat == currentPt.lat &&
              p.lng == currentPt.lng &&
              p.time == currentPt.time));
      if (containsPoint) {
        return (seg.address.isNotEmpty && seg.address != '--') ? seg.address : lastKnownAddress;
      }
    }
    return lastKnownAddress;
  }

  Future<void> _resolveAddress(PlaybackRoutePoint? point, {bool force = false}) async {
    if (point == null) return;

    // 1. Try segment address first
    final segAddress = _getSegmentAddress(point);
    if (segAddress != '--' && segAddress.isNotEmpty) {
      if (_currentAddressLabel != segAddress) {
        _currentAddressLabel = segAddress;
        notifyListeners();
      }
      return;
    }

    // 2. Otherwise, use reverse geocoding
    // Create cache key based on coordinates rounded to 4 decimal places (~11 meters)
    final String cacheKey = '${point.lat.toStringAsFixed(4)},${point.lng.toStringAsFixed(4)}';
    
    if (_playbackAddressCache.containsKey(cacheKey)) {
      final cached = _playbackAddressCache[cacheKey]!;
      if (_currentAddressLabel != cached) {
        _currentAddressLabel = cached;
        notifyListeners();
      }
      return;
    }
    
    // Rate limit geocoding globally to once every 2 seconds to avoid spamming
    if (!force) {
      final now = DateTime.now();
      if (now.difference(_lastGeocodeTime) < const Duration(seconds: 2)) {
        return;
      }
    }
    
    if (_isGeocoding && !force) return;
    
    _isGeocoding = true;
    _lastGeocodeTime = DateTime.now();
    
    try {
      final List<geocoding.Placemark> placemarks = await geocoding
          .placemarkFromCoordinates(point.lat, point.lng)
          .timeout(const Duration(seconds: 3));
      
      if (placemarks.isNotEmpty) {
        final geocoding.Placemark place = placemarks.first;
        final List<String> parts = [];
        
        void addIfValid(String? val) {
          if (val == null || val.trim().isEmpty || val.trim() == '-') return;
          final cleanVal = val.trim();
          for (final part in parts) {
            if (part.toLowerCase().contains(cleanVal.toLowerCase()) ||
                cleanVal.toLowerCase().contains(part.toLowerCase())) {
              if (cleanVal.length > part.length) {
                final index = parts.indexOf(part);
                parts[index] = cleanVal;
              }
              return;
            }
          }
          parts.add(cleanVal);
        }
        
        addIfValid(place.name);
        addIfValid(place.subThoroughfare);
        addIfValid(place.thoroughfare);
        addIfValid(place.street);
        addIfValid(place.subLocality);
        addIfValid(place.locality);
        addIfValid(place.subAdministrativeArea);
        addIfValid(place.administrativeArea);
        
        String resolvedAddress = parts.join(", ");
        if (resolvedAddress.isEmpty) {
          resolvedAddress = place.name ?? 'Location resolved';
        }
        
        _playbackAddressCache[cacheKey] = resolvedAddress;
        
        if (currentPoint == point) {
          _currentAddressLabel = resolvedAddress;
          notifyListeners();
        }
      }
    } catch (e) {
      log('PlaybackProvider: Address geocoding failed: $e');
    } finally {
      _isGeocoding = false;
    }
  }

  /// Total number of driving (trip) segments.
  int get totalTrips => _routeData.segments.where((s) => s.type == 'R').length;

  /// Total number of stop/parking segments.
  int get totalStops => _routeData.segments.where((s) => s.type == 'P').length;

  /// Maximum speed (kph) across all GPS points.
  double get maxSpeedKmh {
    if (points.isEmpty) return 0.0;
    double max = 0.0;
    for (final p in points) {
      if (p.speed > max) max = p.speed;
    }
    return max;
  }

  /// Total distance in km (numeric) from the summary string.
  double get totalDistanceKm {
    final raw = _routeData.summary.totalDistance;
    final num = double.tryParse(raw.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    return num;
  }

  /// Maximum distance across trips — used for progress bar scale.
  double get maxTripDistanceKm {
    double max = 0.0;
    for (final s in _routeData.segments) {
      if (s.type == 'R' && s.distanceKm > max) max = s.distanceKm;
    }
    return max == 0.0 ? 1.0 : max;
  }

  /// Total stop hours in seconds — used for progress bar.
  int get totalStopSeconds {
    int total = 0;
    for (final s in _routeData.segments) {
      if (s.type == 'P') total += s.durationSeconds;
    }
    return total;
  }

  /// Max stop duration seconds — for progress bar scale.
  int get maxStopSeconds {
    int max = 0;
    for (final s in _routeData.segments) {
      if (s.type == 'P' && s.durationSeconds > max) max = s.durationSeconds;
    }
    return max == 0 ? 1 : max;
  }

  /// The last driving segment ("Last Trip" data).
  PlaybackSegment? get lastTripSegment {
    for (int i = _routeData.segments.length - 1; i >= 0; i--) {
      if (_routeData.segments[i].type == 'R') return _routeData.segments[i];
    }
    return null;
  }

  /// Formatted total stop duration label.
  String get totalStopDurationLabel => _routeData.summary.stopDuration;

  /// All LatLng points for rendering the polyline.
  List<LatLng> get polylinePoints =>
      points.map((p) => LatLng(p.lat, p.lng)).toList();

  /// Start LatLng — used by the map for the P marker.
  LatLng? get startLatLng =>
      points.isNotEmpty ? LatLng(points.first.lat, points.first.lng) : null;

  /// End LatLng — used by the map for the E marker.
  LatLng? get endLatLng =>
      points.isNotEmpty ? LatLng(points.last.lat, points.last.lng) : null;

  /// Bearing in degrees between current point and next — used by map.
  double get currentBearing {
    return mapFrameListenable.value.bearing;
  }

  // ─── Custom Date Bottom Sheet ──────────────────────────────────────────────

  /// Shows the custom date+time bottom sheet. The provider orchestrates this
  /// to keep all logic out of the UI. The callback [onLoaded] is called with
  /// the device id when the user confirms, so the caller can trigger loadRoute.
  Future<void> showCustomDateBottomSheet(
    BuildContext context, {
    required int deviceId,
  }) async {
    DateTime tempDate = _selectedDate;
    TimeOfDay tempTime = _selectedTime;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.kWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _CustomDateTimeSheet(
          initialDate: tempDate,
          initialTime: tempTime,
          onConfirm: (date, time) {
            _selectedDate = date;
            _selectedTime = time;
            _filterIndex = -1;
            notifyListeners();
            loadRoute(deviceId, date);
          },
        );
      },
    );
  }

  // ─── Actions ──────────────────────────────────────────────────────────────

  /// Load route history for [deviceId] on [date].
  Future<void> loadRoute(int deviceId, DateTime date) async {
    log('PlaybackProvider: loadRoute called with deviceId: $deviceId, date: $date');
    _stopTimer();
    _isPlaying = false;
    _currentProgress = 0.0;
    _boundsSet = false;
    mapFrameListenable.value = PlaybackMapFrame.empty;
    _selectedDate = date;
    _isLoading = true;
    _error = null;
    _routeData = PlaybackRouteData.empty;
    _currentAddressLabel = '--';
    _stopWindows = const [];
    _stopMarkers = <Marker>{};
    _pointTimeCache.clear();
    notifyListeners();

// CHANGED THE CAR SIZE FROM 32 TO 24 TO MATCH LIVE LOCATION ICON SIZE
    try {
      await loadCarIcon(24, deviceId: deviceId); // 32 px per-device icon
      _routeData = await PlaybackService.instance.fetchRouteHistory(
        deviceId: deviceId,
        date: date,
      );
      log('PlaybackProvider: loaded ${_routeData.points.length} points, '
          '${_routeData.segments.length} segments');
      _buildStopWindows();
      _publishMapFrame();
      _resolveAddress(currentPoint, force: true);
      fitRouteBounds();
    } catch (e) {
      log('PlaybackProvider error: $e');
      _error = e.toString().replaceFirst('Exception: ', '');
      _routeData = PlaybackRouteData.empty;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Start animating the marker along the route.
  void play() {
    log('PlaybackProvider: play called');
    if (!hasData || _isPlaying) return;
    if (_currentProgress >= points.length - 1) {
      _currentProgress = 0.0;
      _publishMapFrame();
    }
    _isFollowing = true;
    _isPlaying = true;
    _lastTickMs = DateTime.now().millisecondsSinceEpoch;
    notifyListeners();
    _startTimer();
  }

  /// Pause the animation.
  void pause() {
    log('PlaybackProvider: pause called');
    _isPlaying = false;
    _stopTimer();
    _resolveAddress(currentPoint, force: true);
    notifyListeners();
  }

  /// Toggle between play and pause.
  void togglePlayPause() {
    log('PlaybackProvider: togglePlayPause called');
    if (_isPlaying) {
      pause();
    } else {
      play();
    }
  }

  /// Seek to a position via the slider [fraction] (0.0 – 1.0).
  void seek(double fraction) {
    log('PlaybackProvider: seek called with fraction: $fraction');
    if (points.isEmpty) return;
    _currentProgress = (fraction * (points.length - 1))
        .clamp(0.0, points.length - 1.0)
        .toDouble();
    _isFollowing = true;
    _publishMapFrame();
    
    // Debounce geocoding when scrubbing the slider
    _seekGeocodeTimer?.cancel();
    _seekGeocodeTimer = Timer(const Duration(milliseconds: 300), () {
      _resolveAddress(currentPoint, force: true);
    });

    fitRouteCameraToCurrentPosition();
    notifyListeners();
  }

  /// Cycle through playback speeds: 1× → 2× → 3× → 1×.
  void cycleSpeed() {
    log('PlaybackProvider: cycleSpeed called');
    _speedIndex = (_speedIndex + 1) % _speeds.length;
    log('PlaybackProvider: new playback speed: $playbackSpeedLabel');
    if (_isPlaying) {
      _stopTimer();
      _startTimer();
    }
    notifyListeners();
  }

  /// Directly set playback speed to [speed] (must be in [_speeds]).
  void setSpeed(int speed) {
    final idx = _speeds.indexOf(speed);
    if (idx == -1 || idx == _speedIndex) return;
    _speedIndex = idx;
    log('PlaybackProvider: setSpeed → $playbackSpeedLabel');
    if (_isPlaying) {
      _stopTimer();
      _startTimer();
    }
    notifyListeners();
  }

  // ─── Timer ────────────────────────────────────────────────────────────────

  void _startTimer() {
    _lastTickMs = DateTime.now().millisecondsSinceEpoch;
    _playbackTimer = Timer.periodic(
      const Duration(milliseconds: _playbackFrameMs),
      (_) => _tick(),
    );
  }

  void _tick() {
    final int nowMs = DateTime.now().millisecondsSinceEpoch;
    final double deltaSeconds = (nowMs - _lastTickMs) / 1000.0;
    _lastTickMs = nowMs;

    _currentProgress +=
        deltaSeconds * _basePointsPerSecond * playbackSpeed.toDouble();

    if (_currentProgress >= points.length - 1) {
      _currentProgress = points.length - 1.0;
      _publishMapFrame();
      _isPlaying = false;
      _stopTimer();
      _resolveAddress(currentPoint, force: true);
      notifyListeners();
      return;
    }

    _publishMapFrame();
    if (nowMs - _lastUiNotifyMs >= _uiNotifyFrameMs) {
      _lastUiNotifyMs = nowMs;
      notifyListeners();
    }
  }

  void _stopTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = null;
  }

  // ─── Private Helpers ──────────────────────────────────────────────────────

  String _formatTime(String raw) {
    if (raw.isEmpty) return '--:--:--';
    try {
      final dt = AppFormatter.parseUtcToLocal(raw);
      if (dt == null) return '--:--:--';
      return DateFormat('HH:mm:ss').format(dt);
    } catch (_) {
      if (raw.length >= 8) return raw.substring(0, 8);
      return raw;
    }
  }

  double _rad(double deg) => deg * math.pi / 180.0;

  double _bearingBetween(LatLng a, LatLng b) {
    final double dLng = _rad(b.longitude - a.longitude);
    final double y = math.sin(dLng) * math.cos(_rad(b.latitude));
    final double x = math.cos(_rad(a.latitude)) * math.sin(_rad(b.latitude)) -
        math.sin(_rad(a.latitude)) *
            math.cos(_rad(b.latitude)) *
            math.cos(dLng);
    return (math.atan2(y, x) * 180.0 / math.pi + 360) % 360;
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

  void _publishMapFrame() {
    if (points.isEmpty) {
      mapFrameListenable.value = PlaybackMapFrame.empty;
      return;
    }

    if (points.length == 1) {
      final point = points.first;
      mapFrameListenable.value = PlaybackMapFrame(
        position: LatLng(point.lat, point.lng),
        bearing: 0.0,
      );
      return;
    }

    final int fromIndex =
        _currentProgress.floor().clamp(0, points.length - 2).toInt();
    final int toIndex = fromIndex + 1;
    final double t = (_currentProgress - fromIndex).clamp(0.0, 1.0).toDouble();
    final PlaybackRoutePoint from = points[fromIndex];
    final PlaybackRoutePoint to = points[toIndex];

    final LatLng fromLatLng = LatLng(from.lat, from.lng);
    final LatLng toLatLng = LatLng(to.lat, to.lng);
    final LatLng interpolatedLatLng = LatLng(
      from.lat + (to.lat - from.lat) * t,
      from.lng + (to.lng - from.lng) * t,
    );

    double bearing;
    if (to.course != null) {
      bearing = to.course!;
    } else {
      final double distance =
          _calculateDistance(from.lat, from.lng, to.lat, to.lng);
      if (distance >= 2.0) {
        bearing = _bearingBetween(fromLatLng, toLatLng);
      } else {
        bearing = mapFrameListenable.value.bearing;
      }
    }

    mapFrameListenable.value = PlaybackMapFrame(
      position: interpolatedLatLng,
      bearing: bearing,
    );
    _refreshMarkerListenable(); // push new marker position without widget rebuild

    _resolveAddress(currentPoint);

    if (_isFollowing) {
      fitRouteCameraToCurrentPosition();
    }
  }

  /// Builds the current Set<Marker> from the latest mapFrameListenable frame.
  Set<Marker> _buildMarkerSet() {
    final frame = mapFrameListenable.value;
    return <Marker>{
      ..._stopMarkers,
      if (startLatLng != null)
        Marker(
          markerId: const MarkerId('start'),
          position: startLatLng!,
          icon: startIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(title: 'Start'),
        ),
      if (endLatLng != null)
        Marker(
          markerId: const MarkerId('end'),
          position: endLatLng!,
          icon: endIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'End'),
        ),
      if (frame.position != null && points.length >= 2)
        Marker(
          markerId: const MarkerId('vehicle'),
          position: frame.position!,
          icon: carIcon ?? BitmapDescriptor.defaultMarker,
          anchor: const Offset(0.5, 0.5),
          flat: true,
          rotation: frame.bearing,
        ),
    };
  }

  void _refreshMarkerListenable() {
    markerListenable.value = _buildMarkerSet();
  }

  void setMapController(GoogleMapController controller) {
    mapController = controller;
    fitRouteBounds();
  }

  void fitRouteBounds() {
    if (_boundsSet || mapController == null || points.length < 2) return;
    _boundsSet = true;
    double minLat = points.first.lat;
    double maxLat = points.first.lat;
    double minLng = points.first.lng;
    double maxLng = points.first.lng;
    for (final point in points) {
      minLat = math.min(minLat, point.lat);
      maxLat = math.max(maxLat, point.lat);
      minLng = math.min(minLng, point.lng);
      maxLng = math.max(maxLng, point.lng);
    }
    mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        80.0,
      ),
    );
  }

  void fitRouteCameraToCurrentPosition() {
    final LatLng? position = currentLatLng;
    if (position == null || mapController == null) return;
    // North-up (bearing=0, tilt=0) matches the live screen:
    // the car icon rotation already shows the vehicle heading —
    // rotating/tilting the camera causes jitter and disorientation.
    isProgrammaticMove = true;
    mapController!
        .animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position,
          zoom: 17.2,
          bearing: 0.0,
          tilt: 0.0,
        ),
      ),
    )
        .then((_) {
      isProgrammaticMove = false;
    }).catchError((_) {
      isProgrammaticMove = false;
    });
  }

  @override
  void dispose() {
    _stopTimer();
    _seekGeocodeTimer?.cancel();
    mapController?.dispose();
    mapFrameListenable.dispose();
    markerListenable.dispose();
    super.dispose();
  }
}

/// A stop (parking segment) with parsed start/end times.
class _StopWindow {
  final PlaybackSegment segment;
  final DateTime start;
  final DateTime end;
  const _StopWindow(this.segment, this.start, this.end);
}

// ─── Internal Bottom Sheet Widget ─────────────────────────────────────────────
// Kept here (not in UI layer) so that all date/time logic stays in the provider
// package. This is a private implementation detail of PlaybackProvider.

class _CustomDateTimeSheet extends StatefulWidget {
  final DateTime initialDate;
  final TimeOfDay initialTime;
  final void Function(DateTime date, TimeOfDay time) onConfirm;

  const _CustomDateTimeSheet({
    required this.initialDate,
    required this.initialTime,
    required this.onConfirm,
  });

  @override
  State<_CustomDateTimeSheet> createState() => _CustomDateTimeSheetState();
}

class _CustomDateTimeSheetState extends State<_CustomDateTimeSheet> {
  late DateTime _date;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate;
    _time = widget.initialTime;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.kPrimary,
            onPrimary: AppColors.kWhite,
            onSurface: AppColors.kBlack,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: AppColors.kPrimary),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.kPrimary,
            onPrimary: AppColors.kWhite,
            onSurface: AppColors.kBlack,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: AppColors.kPrimary),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final String dateLabel = DateFormat('MMMM d, yyyy').format(_date);
    final String timeLabel = _time.format(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Handle ───────────────────────────────────────────────
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.kGrey50,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Title ────────────────────────────────────────────────
          Text(
            'playback.select_custom'.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'playback.choose_playback_desc'.tr(),
            style: TextStyle(
              fontSize: 13,
              color: AppColors.kgrey,
            ),
          ),
          const SizedBox(height: 24),

          // ── Date Row ─────────────────────────────────────────────
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.klightGrey,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.kGrey50.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_rounded,
                      color: AppColors.kPrimary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      dateLabel,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.kBlack,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      color: AppColors.kgrey, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Time Row ─────────────────────────────────────────────
          GestureDetector(
            onTap: _pickTime,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.klightGrey,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.kGrey50.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time_rounded,
                      color: AppColors.kPrimary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      timeLabel,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.kBlack,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded,
                      color: AppColors.kgrey, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ── Confirm Button ────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onConfirm(_date, _time);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.kPrimary,
                foregroundColor: AppColors.kWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                'playback.confirm'.tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}