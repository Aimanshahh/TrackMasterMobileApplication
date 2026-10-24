import 'package:flutter/material.dart';
import 'package:track_master/models/alerts/alert_model.dart';
import 'package:track_master/services/alert_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/constants/api_constants.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/utils/app_snackbar.dart';

class AlertsManagementProvider extends ChangeNotifier {
  static const String _tag = 'AlertsManagementProvider';

  List<AlertModel> _alerts = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Dropdown list data for Alert Types
  final List<String> alertTypes = [
    'overspeed',
    'geofence',
    'offline_duration',
    'ignition_duration',
    'custom'
  ];

  // Geofence data for dropdown selector
  List<Map<String, dynamic>> _geofences = [];
  bool _isLoadingGeofences = false;

  List<AlertModel> get alerts => _alerts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Map<String, dynamic>> get geofences => _geofences;
  bool get isLoadingGeofences => _isLoadingGeofences;

  // Statistics getters
  int get activeAlertsCount => _alerts.where((a) => a.active).length;
  int get inactiveAlertsCount => _alerts.where((a) => !a.active).length;
  int get alertTypesCount {
    final types = _alerts.map((a) => a.type).toSet();
    return types.length;
  }

  // ─── Create/Edit Alert Form State & Controllers ────────────────────────────
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController webhookUrlController = TextEditingController();

  String? selectedType = 'overspeed';
  bool active = true;

  List<int> selectedDeviceIds = [];
  List<int> selectedGeofenceIds = [];

  bool soundNotification = false;
  bool autoHidePopup = false;
  bool pushNotification = false;
  bool emailNotification = false;
  bool webhookNotification = false;
  bool roboCallNotification = false;
  String? selectedRoboCallType = '32';

  /// Prepares form fields for creating a new alert.
  void initCreateAlert() {
    nameController.clear();
    emailController.clear();
    webhookUrlController.clear();
    selectedType = 'overspeed';
    active = true;
    selectedDeviceIds = [];
    selectedGeofenceIds = [];
    soundNotification = false;
    autoHidePopup = false;
    pushNotification = false;
    emailNotification = false;
    webhookNotification = false;
    roboCallNotification = false;
    selectedRoboCallType = '32';
  }

  /// Prepares form fields for editing an existing alert.
  void initEditAlert(AlertModel alert) {
    nameController.text = alert.name;
    emailController.text = alert.email;
    webhookUrlController.text = alert.webhookUrl;
    selectedType = alert.type;
    active = alert.active;
    selectedDeviceIds = List.from(alert.deviceIds);
    selectedGeofenceIds = List.from(alert.geofenceIds);
    soundNotification = alert.soundNotification;
    autoHidePopup = alert.autoHidePopup;
    pushNotification = alert.pushNotification;
    emailNotification = alert.emailNotification;
    webhookNotification = alert.webhookNotification;
    roboCallNotification = alert.roboCallNotification;
    selectedRoboCallType = alert.roboCallType ?? '32';
  }

  void toggleActiveState(bool val) {
    active = val;
    notifyListeners();
  }

  void toggleSoundState(bool val) {
    soundNotification = val;
    notifyListeners();
  }

  void toggleAutoHideState(bool val) {
    autoHidePopup = val;
    notifyListeners();
  }

  void togglePushState(bool val) {
    pushNotification = val;
    notifyListeners();
  }

  void toggleEmailState(bool val) {
    emailNotification = val;
    notifyListeners();
  }

  void toggleWebhookState(bool val) {
    webhookNotification = val;
    notifyListeners();
  }

  void toggleRoboCallState(bool val) {
    roboCallNotification = val;
    notifyListeners();
  }

  void setRoboCallType(String? val) {
    selectedRoboCallType = val;
    notifyListeners();
  }

  void setAlertType(String? val) {
    selectedType = val;
    notifyListeners();
  }

  void setDeviceSelection(List<int> ids) {
    selectedDeviceIds = ids;
    notifyListeners();
  }

  void setGeofenceSelection(List<int> ids) {
    selectedGeofenceIds = ids;
    notifyListeners();
  }

  // ─── Fetch Alerts ──────────────────────────────────────────────────────────

  Future<void> fetchAlerts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<AlertModel> fetched = await AlertService.instance.getAlerts();
      _alerts = fetched;
      AppLogger.i('[$_tag] Fetched ${fetched.length} alerts.');
    } on AppException catch (e) {
      _errorMessage = e.message;
      AppLogger.e('[$_tag] Error fetching alerts: ${e.message}');
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while fetching alerts.';
      AppLogger.e('[$_tag] Unexpected error fetching alerts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Fetch Geofences ───────────────────────────────────────────────────────

  Future<void> fetchGeofences() async {
    _isLoadingGeofences = true;
    notifyListeners();

    try {
      final String? hash = SharedPreferenceService.instance.getApiHash();
      if (hash == null || hash.isEmpty) return;

      final dynamic raw = await ApiService.instance.getRaw(
        ApiConstants.getGeofences,
        queryParameters: <String, dynamic>{'user_api_hash': hash},
      );

      final List<Map<String, dynamic>> loadedGeofences = [];

      void addGeofenceItem(dynamic item) {
        if (item is Map) {
          final idVal = item['id'];
          final nameVal = item['name'];
          if (idVal != null && nameVal != null) {
            loadedGeofences.add({
              'id': int.tryParse(idVal.toString()) ?? 0,
              'name': nameVal.toString(),
            });
          }
        }
      }

      if (raw is List) {
        for (var item in raw) {
          addGeofenceItem(item);
        }
      } else if (raw is Map) {
        final dynamic inner =
            raw['geofences'] ?? raw['data'] ?? raw['items'] ?? raw;
        if (inner is List) {
          for (var item in inner) {
            addGeofenceItem(item);
          }
        } else if (inner is Map) {
          for (var item in inner.values) {
            addGeofenceItem(item);
          }
        }
      }

      _geofences = loadedGeofences.where((g) => g['id'] > 0).toList();
      AppLogger.i('[$_tag] Loaded ${_geofences.length} geofences.');
    } catch (e) {
      AppLogger.e('[$_tag] Error loading geofences: $e');
    } finally {
      _isLoadingGeofences = false;
      notifyListeners();
    }
  }

  // ─── Toggle Alert Active Status ───────────────────────────────────────────

  Future<bool> toggleAlertActive(AlertModel alert, bool newValue) async {
    AppLogger.d('[$_tag] Toggling alert ${alert.id} to active=$newValue');

    // Update local state first for instant responsiveness
    final int index = _alerts.indexWhere((a) => a.id == alert.id);
    if (index != -1) {
      final oldAlert = _alerts[index];
      _alerts[index] = AlertModel(
        id: oldAlert.id,
        name: oldAlert.name,
        active: newValue,
        type: oldAlert.type,
        deviceIds: oldAlert.deviceIds,
        geofenceIds: oldAlert.geofenceIds,
        soundNotification: oldAlert.soundNotification,
        autoHidePopup: oldAlert.autoHidePopup,
        pushNotification: oldAlert.pushNotification,
        emailNotification: oldAlert.emailNotification,
        webhookNotification: oldAlert.webhookNotification,
        roboCallNotification: oldAlert.roboCallNotification,
        email: oldAlert.email,
        webhookUrl: oldAlert.webhookUrl,
        roboCallType: oldAlert.roboCallType,
        createdAt: oldAlert.createdAt,
      );
      notifyListeners();

      try {
        final Map<String, dynamic> response =
            await AlertService.instance.saveAlert(_alerts[index]);
        if (response['status'] == 0) {
          // Revert on server failure
          _alerts[index] = oldAlert;
          notifyListeners();
          AppLogger.w('[$_tag] Failed to toggle status on server, reverted.');
          return false;
        }
        AppLogger.i('[$_tag] Status successfully toggled on server.');
        return true;
      } catch (e) {
        // Revert on error
        _alerts[index] = oldAlert;
        notifyListeners();
        AppLogger.e('[$_tag] Error toggling alert status: $e');
        return false;
      }
    }
    return false;
  }

  // ─── Save Alert Form Submission (with context snackbars) ──────────────────

  Future<bool> submitAlertForm(BuildContext context,
      {int? alertId, String? alertCreatedAt}) async {
    final String name = nameController.text.trim();
    AppLogger.i(
        '[$_tag] submitAlertForm called for ID: $alertId, Name: "$name", Type: "$selectedType"');

    if (name.isEmpty) {
      AppLogger.w('[$_tag] Validation failed: Alert Name is empty');
      AppSnackbar.error(context, 'Alert Name is required');
      return false;
    }

    if (selectedDeviceIds.isEmpty) {
      AppLogger.w('[$_tag] Validation failed: Selected device IDs are empty');
      AppSnackbar.error(context, 'Please select at least one device');
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final String enteredEmail = emailController.text.trim();
    final bool hasEmail = enteredEmail.isNotEmpty;

    final alertToSave = AlertModel(
      id: alertId,
      name: name,
      active: active,
      type: selectedType ?? 'overspeed',
      deviceIds: selectedDeviceIds,
      geofenceIds: selectedType == 'geofence' ? selectedGeofenceIds : const [],
      soundNotification: false,
      autoHidePopup: false,
      pushNotification:
          true, // Enable push notifications by default for events log
      emailNotification: hasEmail,
      webhookNotification: false,
      roboCallNotification: false,
      email: enteredEmail,
      webhookUrl: '',
      roboCallType: null,
      createdAt: alertCreatedAt,
    );

    try {
      AppLogger.i(
          '[$_tag] Sending saveAlert request for: ${alertToSave.toMap()}');
      final Map<String, dynamic> response =
          await AlertService.instance.saveAlert(alertToSave);
      if (response['status'] == 0 || response['status'] == '0') {
        final err = response['message']?.toString() ??
            'Failed to save alert configuration.';
        AppLogger.e('[$_tag] Server returned failure status: $err');
        AppSnackbar.error(context, err);
        return false;
      }
      AppLogger.i('[$_tag] Alert saved successfully. Response: $response');
      AppSnackbar.success(context, 'Alert saved successfully!');
      // Refresh list
      await fetchAlerts();
      return true;
    } on AppException catch (e) {
      AppLogger.e('[$_tag] AppException during saveAlert: ${e.message}');
      AppSnackbar.error(context, e.message);
      return false;
    } catch (e) {
      AppLogger.e('[$_tag] Unexpected error during saveAlert: $e');
      AppSnackbar.error(context, 'An unexpected error occurred.');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Delete Alert ──────────────────────────────────────────────────────────

  Future<bool> deleteAlert(int alertId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> response =
          await AlertService.instance.destroyAlert(alertId);
      if (response['status'] == 0 || response['status'] == '0') {
        _errorMessage =
            response['message']?.toString() ?? 'Failed to delete alert.';
        return false;
      }

      // Remove locally instantly
      _alerts.removeWhere((a) => a.id == alertId);
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while deleting alert.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    webhookUrlController.dispose();
    super.dispose();
  }
}
