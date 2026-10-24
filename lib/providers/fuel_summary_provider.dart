import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/fuel_summary_model.dart';
import 'package:track_master/services/fuel_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';

/// State management layer for the Fuel Summary Screen.
///
/// Instantiates text controllers, processes metrics, and handles snackbars.
class FuelSummaryProvider extends ChangeNotifier {
  static const String _tag = 'FuelSummaryProvider';
  final DateFormat _apiDateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  // ─── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController dateFromController = TextEditingController();
  final TextEditingController dateToController = TextEditingController();

  // ─── State ────────────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasError = false;
  bool get hasError => _hasError;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<FuelVehicleSummary> _summaries = [];
  List<FuelVehicleSummary> get summaries => _summaries;

  // ─── Cumulative Metrics ───────────────────────────────────────────────────
  double _totalFuelConsumed = 0.0;
  double get totalFuelConsumed => _totalFuelConsumed;

  int _totalRefuels = 0;
  int get totalRefuels => _totalRefuels;

  int _totalThefts = 0;
  int get totalThefts => _totalThefts;

  // ─── Date Ranges ──────────────────────────────────────────────────────────
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _endDate = DateTime.now();

  FuelSummaryProvider() {
    _initDates();
  }

  void _initDates() {
    dateFromController.text = _apiDateFormat.format(
      DateTime(_startDate.year, _startDate.month, _startDate.day, 0, 0, 0),
    );
    dateToController.text = _apiDateFormat.format(
      DateTime(_endDate.year, _endDate.month, _endDate.day, 23, 59, 59),
    );
  }

  void updateStartDate(
    BuildContext context,
    DateTime date,
    List<DeviceModel> devices, {
    bool hasDeviceError = false,
    String deviceErrorMessage = '',
  }) {
    _startDate = date;
    dateFromController.text = _apiDateFormat.format(
      DateTime(_startDate.year, _startDate.month, _startDate.day, 0, 0, 0),
    );
    notifyListeners();
    fetchFuelSummary(
      context,
      devices,
      hasDeviceError: hasDeviceError,
      deviceErrorMessage: deviceErrorMessage,
    );
  }

  void updateEndDate(
    BuildContext context,
    DateTime date,
    List<DeviceModel> devices, {
    bool hasDeviceError = false,
    String deviceErrorMessage = '',
  }) {
    _endDate = date;
    dateToController.text = _apiDateFormat.format(
      DateTime(_endDate.year, _endDate.month, _endDate.day, 23, 59, 59),
    );
    notifyListeners();
    fetchFuelSummary(
      context,
      devices,
      hasDeviceError: hasDeviceError,
      deviceErrorMessage: deviceErrorMessage,
    );
  }

  // ─── Fetch ────────────────────────────────────────────────────────────────
  Future<void> fetchFuelSummary(
    BuildContext context,
    List<DeviceModel> devices, {
    bool hasDeviceError = false,
    String deviceErrorMessage = '',
  }) async {
    if (devices.isEmpty) {
      _summaries = [];
      _calculateCumulativeMetrics();
      if (hasDeviceError) {
        _hasError = true;
        _errorMessage = deviceErrorMessage;
      } else {
        _hasError = false;
        _errorMessage = '';
      }
      notifyListeners();
      return;
    }

    _isLoading = true;
    _hasError = false;
    _errorMessage = '';
    notifyListeners();

    try {
      // Filter out any devices with null IDs for type-safety
      final validDevices = devices.where((d) => d.id != null).toList();

      final response = await FuelService.instance.getFuelSummary(
        devices: validDevices,
        dateFrom: dateFromController.text,
        dateTo: dateToController.text,
      );

      _summaries = response.summaries;
      _calculateCumulativeMetrics();
      _hasError = false;
    } on AppException catch (e) {
      _hasError = true;
      _errorMessage = e.message;
      if (context.mounted) {
        AppSnackbar.error(context, e.message);
      }
    } catch (e) {
      AppLogger.e('[$_tag] Fetch fuel summary failed: $e');
      _hasError = true;
      _errorMessage = 'Failed to load fuel data. Please try again.';
      if (context.mounted) {
        AppSnackbar.error(context, _errorMessage);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateCumulativeMetrics() {
    double fuel = 0.0;
    int refuels = 0;
    int thefts = 0;

    for (final s in _summaries) {
      fuel += s.fuelConsumed ?? 0.0;
      refuels += s.refuelCount ?? 0;
      thefts += s.theftCount ?? 0;
    }

    _totalFuelConsumed = fuel;
    _totalRefuels = refuels;
    _totalThefts = thefts;
  }

  @override
  void dispose() {
    dateFromController.dispose();
    dateToController.dispose();
    super.dispose();
  }
}
