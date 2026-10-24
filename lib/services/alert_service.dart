import 'package:track_master/models/alerts/alert_model.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/api_service.dart';
import 'package:track_master/utils/app_exception.dart';
import 'package:track_master/utils/app_logger.dart';
import 'package:track_master/constants/api_constants.dart';

/// Service class to communicate with GPSWOX / GPS Server alerts API endpoints.
class AlertService {
  AlertService._();

  static final AlertService instance = AlertService._();

  static const String _tag = 'AlertService';

  // ─── Fetch Alerts ──────────────────────────────────────────────────────────

  /// GET /get_alerts
  ///
  /// Returns a [List<AlertModel>] on success.
  /// Throws [AppException] on failure.
  Future<List<AlertModel>> getAlerts() async {
    AppLogger.d('[$_tag] getAlerts() called');
    final String? hash = SharedPreferenceService.instance.getApiHash();

    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final dynamic raw = await ApiService.instance.getRaw(
      ApiConstants.getAlerts,
      queryParameters: <String, dynamic>{'user_api_hash': hash},
    );

    AppLogger.d('[$_tag] getAlerts response raw: $raw');

    final List<AlertModel> alerts = [];
    try {
      if (raw is List) {
        for (var item in raw) {
          if (item is Map) {
            alerts.add(AlertModel.fromMap(item.cast<String, dynamic>()));
          }
        }
      } else if (raw is Map) {
        final dynamic inner = raw['alerts'] ?? raw['data'] ?? raw['items'] ?? raw;
        if (inner is List) {
          for (var item in inner) {
            if (item is Map) {
              alerts.add(AlertModel.fromMap(item.cast<String, dynamic>()));
            }
          }
        } else if (inner is Map) {
          for (var item in inner.values) {
            if (item is Map) {
              alerts.add(AlertModel.fromMap(item.cast<String, dynamic>()));
            }
          }
        }
      }
    } catch (e, stack) {
      AppLogger.e('[$_tag] Error parsing alerts: $e', error: e, stackTrace: stack);
    }

    return alerts;
  }

  // ─── Save Alert (Add/Edit) ──────────────────────────────────────────────────

  /// POST /save_alert
  ///
  /// Adds a new alert or updates an existing one.
  /// Throws [AppException] on failure.
  Future<Map<String, dynamic>> saveAlert(AlertModel alert) async {
    AppLogger.d('[$_tag] saveAlert() called with: ${alert.toMap()}');
    final String? hash = SharedPreferenceService.instance.getApiHash();

    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final Map<String, dynamic> data = alert.toMap();
    data['user_api_hash'] = hash;

    final String endpoint = alert.id == null ? ApiConstants.addAlert : ApiConstants.editAlert;
    final Map<String, dynamic> response = await ApiService.instance.post(
      endpoint,
      data: data,
    );

    AppLogger.i('[$_tag] saveAlert response: $response');
    return response;
  }

  // ─── Destroy Alert ─────────────────────────────────────────────────────────

  /// POST /destroy_alert
  ///
  /// Deletes an alert configuration from the GPSWOX server.
  /// Throws [AppException] on failure.
  Future<Map<String, dynamic>> destroyAlert(int alertId) async {
    AppLogger.d('[$_tag] destroyAlert() called for ID: $alertId');
    final String? hash = SharedPreferenceService.instance.getApiHash();

    if (hash == null || hash.isEmpty) {
      throw const AppException(
        'Session expired. Please log in again.',
        statusCode: 401,
      );
    }

    final Map<String, dynamic> response = await ApiService.instance.post(
      ApiConstants.destroyAlert,
      data: <String, dynamic>{
        'user_api_hash': hash,
        'alert_id': alertId,
      },
    );

    AppLogger.i('[$_tag] destroyAlert response: $response');
    return response;
  }
}
