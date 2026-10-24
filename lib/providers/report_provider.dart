import 'package:flutter/material.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/report/report_type_model.dart';
import 'package:track_master/models/report/generated_report_model.dart';
import 'package:track_master/services/report_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'dart:developer' as developer;

/// Business logic and state management provider for the Reports module.
class ReportProvider extends ChangeNotifier {
  static const String _tag = 'ReportProvider';

  // ─── State ────────────────────────────────────────────────────────────────
  List<ReportTypeModel> _types = [];
  List<GeneratedReportModel> _reports = [];
  bool _isLoading = false;
  bool _isGenerating = false;
  String? _errorMessage;

  DeviceModel? _selectedDevice;
  DateTime? _startDate;
  DateTime? _endDate;

  // ─── Getters ──────────────────────────────────────────────────────────────
  List<ReportTypeModel> get types => _types;
  List<GeneratedReportModel> get reports => _reports;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;
  String? get errorMessage => _errorMessage;

  DeviceModel? get selectedDevice => _selectedDevice;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  ReportProvider() {
    // Set default date range to past 7 days
    _endDate = DateTime.now();
    _startDate = _endDate!.subtract(const Duration(days: 7));
  }

  // ─── Actions ──────────────────────────────────────────────────────────────

  void selectDevice(DeviceModel? device) {
    _selectedDevice = device;
    notifyListeners();
  }

  void selectStartDate(DateTime date) {
    _startDate = date;
    notifyListeners();
  }

  void selectEndDate(DateTime date) {
    _endDate = date;
    notifyListeners();
  }

  /// Fetches reports list and templates from API.
  Future<void> fetchReportsData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> data = await ReportService.instance.getReportsData();
      _types = data['types'] as List<ReportTypeModel>;
      _reports = data['reports'] as List<GeneratedReportModel>;
      _errorMessage = null;
    } on AppException catch (e) {
      AppLogger.e('[$_tag] Failed to fetch reports: ${e.message}');
      _errorMessage = e.message;
    } catch (e) {
      AppLogger.e('[$_tag] Unexpected error fetching reports: $e');
      _errorMessage = 'Something went wrong. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Generates a new report and launches the URL to view/download it.
  Future<void> generateReport(BuildContext context, {required int apiTypeId}) async {
    developer.log('\x1B[33m=== 💛 generateReport() Triggered 💛 ===\x1B[0m', name: 'ReportProvider');
    if (_selectedDevice == null) {
      developer.log('\x1B[33m⚠️ generateReport aborted: Selected device is null\x1B[0m', name: 'ReportProvider');
      AppSnackbar.error(context, 'Please select a vehicle first.');
      return;
    }

    if (_startDate == null || _endDate == null) {
      developer.log('\x1B[33m⚠️ generateReport aborted: Start or end date is null\x1B[0m', name: 'ReportProvider');
      AppSnackbar.error(context, 'Please select a valid date range.');
      return;
    }

    if (_startDate!.isAfter(_endDate!)) {
      developer.log('\x1B[33m⚠️ generateReport aborted: Start date is after end date\x1B[0m', name: 'ReportProvider');
      AppSnackbar.error(context, 'Start date must be before end date.');
      return;
    }

    _isGenerating = true;
    notifyListeners();

    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    final String dateFromStr = formatter.format(
      DateTime(_startDate!.year, _startDate!.month, _startDate!.day, 0, 0, 0),
    );
    final String dateToStr = formatter.format(
      DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59),
    );

    developer.log('\x1B[33m📋 Payload Details:\x1B[0m', name: 'ReportProvider');
    developer.log('\x1B[33m  - Type ID: $apiTypeId\x1B[0m', name: 'ReportProvider');
    developer.log('\x1B[33m  - Device ID: ${_selectedDevice!.id}\x1B[0m', name: 'ReportProvider');
    developer.log('\x1B[33m  - Date From: $dateFromStr\x1B[0m', name: 'ReportProvider');
    developer.log('\x1B[33m  - Date To: $dateToStr\x1B[0m', name: 'ReportProvider');

    try {
      developer.log('\x1B[33m📡 Calling ReportService.generateReport...\x1B[0m', name: 'ReportProvider');
      final response = await ReportService.instance.generateReport(
        type: apiTypeId,
        devices: [_selectedDevice!.id ?? 0],
        dateFrom: dateFromStr,
        dateTo: dateToStr,
        format: 'html',
      );

      developer.log('\x1B[33m✅ Report generated successfully! URL: ${response.url}\x1B[0m', name: 'ReportProvider');

      _isGenerating = false;
      notifyListeners();

      final Uri uri = Uri.parse(response.url);
      bool launched = false;
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e) {
        developer.log('\x1B[33m❌ Exception launching URL ${response.url}: $e\x1B[0m', name: 'ReportProvider');
      }

      if (launched) {
        if (context.mounted) {
          AppSnackbar.success(context, 'Report generated! Opening in browser...');
        }
      } else {
        developer.log('\x1B[33m❌ Error: Could not launch URL ${response.url}\x1B[0m', name: 'ReportProvider');
        if (context.mounted) {
          AppSnackbar.error(context, 'Could not open report URL.');
        }
      }

      // Re-fetch reports list to update history list
      fetchReportsData();
    } on AppException catch (e) {
      developer.log('\x1B[33m❌ AppException in generateReport: ${e.message}\x1B[0m', name: 'ReportProvider', error: e);
      _isGenerating = false;
      notifyListeners();
      if (context.mounted) {
        AppSnackbar.error(context, e.message);
      }
    } catch (e) {
      developer.log('\x1B[33m❌ Unexpected error in generateReport: $e\x1B[0m', name: 'ReportProvider', error: e);
      _isGenerating = false;
      notifyListeners();
      AppLogger.e('[$_tag] Unexpected generation error: $e');
      if (context.mounted) {
        AppSnackbar.error(context, 'Failed to generate report. Please try again.');
      }
    }
  }
}
