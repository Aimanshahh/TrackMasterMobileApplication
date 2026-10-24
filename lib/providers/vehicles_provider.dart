import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/services/vehicle_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:track_master/utils/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:track_master/models/devices/device_summary_data.dart';
import 'package:track_master/services/report_service.dart';

import 'package:track_master/prefs/shared_preference_service.dart';

/// Owns ALL business logic for the Vehicles screen.
///
/// Flow: UI → VehiclesProvider → VehicleService → ApiService → GPSWOX API
///
/// Responsibilities:
///  - Fetch + cache the full device list
///  - Client-side pagination (20 items per page)
///  - Debounced search (300 ms) across cached data — no API calls
///  - Real-time status summary (Total / Running / Idle / Stopped / No Data)
///  - Pull-to-refresh + background auto-refresh every 2 s
///  - Loading / refreshing / paginating / error states
///  - ScrollController + SearchController
///  - All error handling — UI never sees raw exceptions
class VehiclesProvider extends ChangeNotifier {
  static const String _tag = 'VehiclesProvider';
  static const int _pageSize = 20;
  static const Duration _autoRefreshInterval = Duration(seconds: 4);
  static const Duration _searchDebounce = Duration(milliseconds: 300);

  // ─── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // ─── Internal lists ───────────────────────────────────────────────────────
  List<DeviceModel> _allDevices = [];
  List<DeviceModel> _filteredDevices = [];
  List<DeviceModel> _displayedDevices = [];
  String? _statusFilter;

  // ─── State ────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool _isApiLoading = false;
  bool _isRefreshing = false;
  bool _isPaginating = false;
  bool _hasError = false;
  String _errorMessage = '';
  int _currentPage = 0;
  bool _hasMorePages = false;
  bool _hasShownExpiryDialog = false;
  final Map<String, String> _addressCache = {};

  DeviceStatusSummary _statusSummary = DeviceStatusSummary.empty;

  // ─── 7-Days Historical Summary State ───────────────────────────────────────
  final Map<int, DeviceSummaryData> _summaryData = {};
  final Map<int, bool> _isLoadingSummary = {};

  DeviceSummaryData getSummaryFor(int deviceId) =>
      _summaryData[deviceId] ?? DeviceSummaryData.empty();

  bool isLoadingSummaryFor(int deviceId) =>
      _isLoadingSummary[deviceId] ?? false;

  // ─── Timers ───────────────────────────────────────────────────────────────
  Timer? _autoRefreshTimer;
  Timer? _debounceTimer;

  // ─── Getters ──────────────────────────────────────────────────────────────
  List<DeviceModel> get displayedDevices => _displayedDevices;
  List<DeviceModel> get allDevices => _allDevices;
  DeviceStatusSummary get statusSummary => _statusSummary;
  String? get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isPaginating => _isPaginating;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  bool get hasMorePages => _hasMorePages;
  bool get isEmpty => !_isLoading && !_hasError && _displayedDevices.isEmpty;
  bool get hasShownExpiryDialog => _hasShownExpiryDialog;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  void setIsSearching(bool val) {
    _isSearching = val;
    notifyListeners();
  }

  void markExpiryDialogShown() {
    _hasShownExpiryDialog = true;
    notifyListeners();
  }

  // ─── Init ─────────────────────────────────────────────────────────────────

  VehiclesProvider() {
    scrollController.addListener(_onScroll);
    searchController.addListener(_onSearchChanged);
  }

  /// Call once when the vehicles screen first mounts.
  Future<void> fetchDevices() async {
    if (_isLoading) return;
    AppLogger.d('[$_tag] fetchDevices() called');
    if (_allDevices.isEmpty) {
      _setLoading(true);
      _clearError();
      await _loadFromApi();
      _setLoading(false);
    } else {
      _clearError();
      // Fetch in background asynchronously without showing full-screen loader
      _loadFromApi();
    }
    _startAutoRefresh();
  }

  /// Silently update devices list in background without showing loader.
  Future<void> fetchDevicesSilently() async {
    await _loadFromApi();
  }

  /// Called by pull-to-refresh.
  Future<void> refresh() async {
    if (_isRefreshing) return;
    AppLogger.d('[$_tag] refresh() called');
    _isRefreshing = true;
    notifyListeners();
    await _loadFromApi();
    _isRefreshing = false;
    notifyListeners();
  }

  /// Re-attempt after an error.
  Future<void> retry() async {
    _clearError();
    await fetchDevices();
  }

  // ─── API call ─────────────────────────────────────────────────────────────

  Future<void> _loadFromApi() async {
    if (_isApiLoading) return;
    _isApiLoading = true;
    try {
      // Limit device list retrieval time to 15 seconds to prevent background locks.
      final List<DeviceModel> devices =
          await VehicleService.instance.getDevices().timeout(
                const Duration(seconds: 15),
              );
      _clearError();
      AppLogger.i('[$_tag] Fetched ${devices.length} devices');
      // Update the master device list and notify all listeners so the map
      // and vehicle list screens see fresh positions immediately.
      _allDevices = devices;
      _statusSummary = DeviceStatusSummary.fromDevices(_allDevices);
      notifyListeners();

      // Extract real user name and email from devices if not set
      if (devices.isNotEmpty) {
        final email = SharedPreferenceService.instance.getUserEmail() ?? '';
        final name = SharedPreferenceService.instance.getUserName() ?? '';
        if (email.isEmpty ||
            email == 'arslan123@gmail.com' ||
            name.isEmpty ||
            name == 'Arslan Tech') {
          for (final device in devices) {
            for (final u in device.users) {
              if (u.email != null &&
                  u.email!.isNotEmpty &&
                  u.email!.contains('@')) {
                await SharedPreferenceService.instance.saveUserEmail(u.email!);
                if (u.name != null && u.name!.isNotEmpty) {
                  await SharedPreferenceService.instance.saveUserName(u.name!);
                }
                AppLogger.i(
                    '[$_tag] User details auto-extracted from device user list: ${u.email}');
                break;
              }
            }
          }
        }
      }
      _applySearch(searchController.text.trim());

      log('================ PROVIDER LOGS ================');
      log('Provider Device Count: ${_allDevices.length}');
      log('Filtered Device Count: ${_filteredDevices.length}');
      log('Visible Device Count : ${_displayedDevices.length}');
      log('ListView Item Count  : ${_displayedDevices.length + (isPaginating ? 1 : 0)}');
      log('===============================================');

      _resolveAddresses();
    } on AppException catch (e) {
      AppLogger.e('[$_tag] AppException: ${e.message}', error: e);
      _setError(e.message);
      if (e.statusCode == 401) {
        AppLogger.i('[$_tag] Session expired (401). Stopping auto-refresh.');
        stopAutoRefresh();
      }
    } catch (e, stack) {
      AppLogger.e('[$_tag] Unexpected error', error: e, stackTrace: stack);
      _setError('Something went wrong. Please try again.');
      if (e.toString().contains('401') ||
          e.toString().contains('Unauthorized') ||
          e.toString().contains('Session expired')) {
        AppLogger.i(
            '[$_tag] Session expired detected in error. Stopping auto-refresh.');
        stopAutoRefresh();
      }
    } finally {
      _isApiLoading = false;
    }
  }

  // ─── Search ───────────────────────────────────────────────────────────────

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_searchDebounce, () {
      _applySearch(searchController.text.trim());
    });
  }

  bool _isSortAscending = true;
  bool get isSortAscending => _isSortAscending;

  void toggleSortOrder() {
    _isSortAscending = !_isSortAscending;
    _applySearch(searchController.text.trim());
  }

  void setStatusFilter(String? filter) {
    if (filter == 'Total' ||
        filter == 'All Vehicles' ||
        filter == null ||
        _statusFilter == filter) {
      _statusFilter = null;
    } else {
      _statusFilter = filter;
    }
    _applySearch(searchController.text.trim());
  }

  void _applySearch(String query) {
    List<DeviceModel> result = List<DeviceModel>.from(_allDevices);

    if (_statusFilter != null) {
      final String filterLower = _statusFilter!.toLowerCase();
      result = result.where((d) {
        if (filterLower == 'running') {
          return d.status == VehicleStatus.running;
        } else if (filterLower == 'idle') {
          return d.status == VehicleStatus.idle;
        } else if (filterLower == 'stopped') {
          return d.status == VehicleStatus.stopped;
        } else if (filterLower == 'no data') {
          return d.status == VehicleStatus.noData;
        } else if (filterLower == 'online') {
          return d.status == VehicleStatus.running ||
              d.status == VehicleStatus.idle ||
              d.status == VehicleStatus.stopped;
        } else if (filterLower == 'offline') {
          return d.status == VehicleStatus.noData;
        }
        return true;
      }).toList();
    }

    if (query.isNotEmpty) {
      final String lower = query.toLowerCase();
      result = result.where((d) => d.searchableText.contains(lower)).toList();
    }

    // Apply Sorting alphabetically by device name
    result.sort((a, b) {
      final String nameA = a.name.toLowerCase();
      final String nameB = b.name.toLowerCase();
      return _isSortAscending ? nameA.compareTo(nameB) : nameB.compareTo(nameA);
    });

    _filteredDevices = result;
    _statusSummary = DeviceStatusSummary.fromDevices(_allDevices);
    _resetPagination();
    notifyListeners();
  }

  // ─── Pagination ───────────────────────────────────────────────────────────

  void _resetPagination() {
    _currentPage = 0;
    _displayedDevices = [];
    _loadNextPage();
  }

  void _loadNextPage() {
    final int start = _currentPage * _pageSize;
    if (start >= _filteredDevices.length) {
      _hasMorePages = false;
      return;
    }
    final int end = (start + _pageSize).clamp(0, _filteredDevices.length);
    _displayedDevices.addAll(_filteredDevices.sublist(start, end));
    _currentPage++;
    _hasMorePages = end < _filteredDevices.length;
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final double maxScroll = scrollController.position.maxScrollExtent;
    final double currentScroll = scrollController.position.pixels;
    final bool nearBottom = currentScroll >= maxScroll - 200;

    if (nearBottom && _hasMorePages && !_isPaginating) {
      _paginate();
    }
  }

  Future<void> _paginate() async {
    _isPaginating = true;
    notifyListeners();
    // Tiny artificial delay so the bottom loader renders.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _loadNextPage();
    _isPaginating = false;
    notifyListeners();
  }

  // ─── External actions ─────────────────────────────────────────────────────

  /// Launches the phone dialler for the given [device] owner phone.
  /// Called by UI via `onTap` — no logic in UI.
  Future<void> launchPhone(DeviceModel device) async {
    final String? phone = device.ownerPhone;
    if (phone == null || phone.trim().isEmpty) return;
    final Uri uri = Uri(scheme: 'tel', path: phone.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      AppLogger.w('[$_tag] Could not launch phone: $phone');
    }
  }

  /// Launches WhatsApp for the given [device] owner phone.
  /// Called by UI via `onTap` — no logic in UI.
  Future<void> launchWhatsApp(DeviceModel device) async {
    final String? phone = device.ownerPhone;
    if (phone == null || phone.trim().isEmpty) return;
    final String digits = phone.replaceAll(RegExp(r'\D'), '');
    final Uri uri = Uri.parse('https://wa.me/$digits');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppLogger.w('[$_tag] Could not launch WhatsApp for: $phone');
    }
  }

  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(_autoRefreshInterval, (_) async {
      AppLogger.d('[$_tag] Auto-refresh triggered');
      await _loadFromApi();
    });
  }

  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  void resumeAutoRefresh() {
    if (_autoRefreshTimer == null && _allDevices.isNotEmpty) {
      _startAutoRefresh();
    }
  }

  Future<void> _resolveAddresses() async {
    final List<DeviceModel> devicesToResolve =
        List<DeviceModel>.from(_allDevices);
    for (final DeviceModel device in devicesToResolve) {
      final double? lat = device.deviceData?.lat;
      final double? lng = device.deviceData?.lng;
      final bool hasLatLng =
          lat != null && lng != null && lat != 0.0 && lng != 0.0;

      if (hasLatLng) {
        final String cacheKey =
            "${lat.toStringAsFixed(5)},${lng.toStringAsFixed(5)}";

        // If we already have it in the cache, use it immediately
        if (_addressCache.containsKey(cacheKey)) {
          _updateDeviceAddress(device.id, _addressCache[cacheKey]!);
          continue;
        }

        // If the coordinate is NOT in the cache, let's geocode it to get the full detailed address
        try {
          // Limit geocoding to 3 seconds to prevent slow OS geocoder from hanging the queue.
          final List<geocoding.Placemark> placemarks =
              await geocoding.placemarkFromCoordinates(lat, lng).timeout(
                    const Duration(seconds: 3),
                  );
          if (placemarks.isNotEmpty) {
            final geocoding.Placemark place = placemarks.first;
            final List<String> parts = [];

            void addIfValid(String? val) {
              if (val == null || val.trim().isEmpty || val.trim() == '-')
                return;
              final cleanVal = val.trim();

              // Avoid adding duplicate or redundant parts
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

            // Cache the result
            _addressCache[cacheKey] = resolvedAddress;

            _updateDeviceAddress(device.id, resolvedAddress);
          }
        } catch (e) {
          AppLogger.w(
              'Geocoding failed for device ${device.name} ($lat, $lng): $e');
        }
      }
    }
  }

  void _updateDeviceAddress(int? deviceId, String resolvedAddress) {
    if (deviceId == null) return;
    final int allIndex = _allDevices.indexWhere((d) => d.id == deviceId);
    if (allIndex != -1) {
      if (_allDevices[allIndex].deviceData?.address == resolvedAddress) {
        return;
      }
      final DeviceModel updated = _allDevices[allIndex].copyWith(
        deviceData: _allDevices[allIndex]
            .deviceData
            ?.copyWith(address: resolvedAddress),
      );
      _allDevices[allIndex] = updated;

      final int filteredIndex =
          _filteredDevices.indexWhere((d) => d.id == deviceId);
      if (filteredIndex != -1) {
        _filteredDevices[filteredIndex] = updated;
      }

      final int displayedIndex =
          _displayedDevices.indexWhere((d) => d.id == deviceId);
      if (displayedIndex != -1) {
        _displayedDevices[displayedIndex] = updated;
      }

      notifyListeners();
    }
  }

  Future<void> updateFuelAverage(
      int deviceId, double avg, String fuelType) async {
    await SharedPreferenceService.instance.saveFuelAverage(deviceId, avg);
    await SharedPreferenceService.instance.saveFuelType(deviceId, fuelType);

    for (int i = 0; i < _allDevices.length; i++) {
      if (_allDevices[i].id == deviceId) {
        _allDevices[i] = _allDevices[i].copyWith();
      }
    }
    for (int i = 0; i < _filteredDevices.length; i++) {
      if (_filteredDevices[i].id == deviceId) {
        _filteredDevices[i] = _filteredDevices[i].copyWith();
      }
    }
    for (int i = 0; i < _displayedDevices.length; i++) {
      if (_displayedDevices[i].id == deviceId) {
        _displayedDevices[i] = _displayedDevices[i].copyWith();
      }
    }

    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    if (_allDevices.isEmpty) {
      _hasError = true;
      _errorMessage = message;
    } else {
      AppLogger.w('Background refresh failed: $message');
    }
    notifyListeners();
  }

  void _clearError() {
    _hasError = false;
    _errorMessage = '';
  }

  /// Triggers a fetch of the 7-days summary report for a specific device.
  Future<void> fetchSummaryFor(int deviceId) async {
    if (_isLoadingSummary[deviceId] == true) return;
    _isLoadingSummary[deviceId] = true;
    notifyListeners();

    // Find device to get its current todayKm
    double? todayKmVal;
    try {
      final device = _allDevices.firstWhere(
        (d) => d.id == deviceId,
        orElse: () => _displayedDevices.firstWhere(
          (d) => d.id == deviceId,
        ),
      );
      todayKmVal = double.tryParse(device.todayKm);
    } catch (_) {
      // ignore
    }

    try {
      final summary = await ReportService.instance
          .fetchSevenDaysSummary(deviceId, todayKm: todayKmVal);
      _summaryData[deviceId] = summary;
    } catch (e) {
      AppLogger.w('Failed to load 7 days summary for device $deviceId: $e');
    } finally {
      _isLoadingSummary[deviceId] = false;
      notifyListeners();
    }
  }

  // ─── Fuel Settings Form State ──────────────────────────────────────────────
  final TextEditingController fuelAvgController = TextEditingController();
  String _selectedFuelType = 'Petrol';
  int? _configuringDeviceId;

  String get selectedFuelType => _selectedFuelType;
  int? get configuringDeviceId => _configuringDeviceId;

  void setSelectedFuelType(String val) {
    _selectedFuelType = val;
    notifyListeners();
  }

  void initFuelSettings(int deviceId) {
    _configuringDeviceId = deviceId;
    final double currentAvg =
        SharedPreferenceService.instance.getFuelAverage(deviceId);
    final String currentType =
        SharedPreferenceService.instance.getFuelType(deviceId);
    fuelAvgController.text = currentAvg.toStringAsFixed(1);
    _selectedFuelType = currentType;
    notifyListeners();
  }

  Future<void> saveFuelSettings(BuildContext context) async {
    if (_configuringDeviceId == null) return;
    final double avg = double.tryParse(fuelAvgController.text) ?? 10.0;
    await updateFuelAverage(_configuringDeviceId!, avg, _selectedFuelType);
    Nav.back();
  }

  // ─── Helper Merges to Prevent Concurrency Race Conditions ──────────────────

  bool _isNewer(DeviceModel current, DeviceModel updated) {
    // 1. Compare rawTime (Unix Epoch timestamp) if available
    final int currentRaw = current.deviceData?.rawTime ?? 0;
    final int updatedRaw = updated.deviceData?.rawTime ?? 0;
    if (currentRaw > 0 && updatedRaw > 0) {
      if (updatedRaw > currentRaw) return true;
      if (updatedRaw < currentRaw) return false;
    }

    // 2. Compare deviceTime or updatedAt strings
    final String currentTimeStr =
        current.deviceData?.deviceTime ?? current.updatedAt ?? '';
    final String updatedTimeStr =
        updated.deviceData?.deviceTime ?? updated.updatedAt ?? '';
    if (currentTimeStr.isNotEmpty && updatedTimeStr.isNotEmpty) {
      try {
        final DateTime currentDt = DateTime.parse(currentTimeStr);
        final DateTime updatedDt = DateTime.parse(updatedTimeStr);
        if (updatedDt.isAfter(currentDt)) return true;
        if (updatedDt.isBefore(currentDt)) return false;

        // If timestamps are identical, accept the update if coordinates or speed have changed
        final double? currentLat = current.deviceData?.lat;
        final double? currentLng = current.deviceData?.lng;
        final double? updatedLat = updated.deviceData?.lat;
        final double? updatedLng = updated.deviceData?.lng;
        final double? currentSpeed = current.deviceData?.speed;
        final double? updatedSpeed = updated.deviceData?.speed;

        if (currentLat != updatedLat ||
            currentLng != updatedLng ||
            currentSpeed != updatedSpeed) {
          return true;
        }
        return false;
      } catch (_) {}
    }

    // Fallback to true if timestamps are unavailable
    return true;
  }

  void _mergeFetchedDevices(List<DeviceModel> fetchedDevices) {
    if (_allDevices.isEmpty) {
      _allDevices = fetchedDevices;
      return;
    }

    for (final fetched in fetchedDevices) {
      if (fetched.id == null) continue;
      final int idx = _allDevices.indexWhere((d) => d.id == fetched.id);
      if (idx == -1) {
        _allDevices.add(fetched);
      } else {
        final current = _allDevices[idx];
        if (_isNewer(current, fetched)) {
          _allDevices[idx] = fetched;
        }
      }
    }
  }

  // ─── Cleanup ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _debounceTimer?.cancel();
    scrollController.dispose();
    searchController.dispose();
    fuelAvgController.dispose();
    super.dispose();
  }
}
