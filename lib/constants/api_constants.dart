/// Centralized registry of every API endpoint used in the app.
///
/// Rules:
///  - NEVER hardcode a URL anywhere else in the codebase.
///  - NEVER hardcode an endpoint anywhere else in the codebase.
///  - All paths are relative to [baseUrl].
class ApiConstants {
  ApiConstants._();

  // ─── Base ──────────────────────────────────────────────────────────────────
  static const String baseUrl = 'http://45.84.138.70/api';

  // ─── Auth ──────────────────────────────────────────────────────────────────
  static const String login = '/login';
  static const String register = '/register';

  // ─── Devices ───────────────────────────────────────────────────────────────
  static const String getDevices = '/get_devices';
  static const String sendGprsCommand = '/send_gprs_command';
  static const String getEvents = '/get_events';
  static const String getReports = '/get_reports';
  static const String generateReport = '/generate_report';
  static const String updateUserProfile = '/update_user_profile';

  // ─── Push notifications ────────────────────────────────────────────────────
  // New portal has no /save-device-token; it uses the standard GPSWOX route.
  static const String saveDeviceToken = '/fcm_token';
  static const String getUserData = '/get_user_data';
  static const String getReport = '/get_report';
  static const String getHistoryRoute = '/get_history';
  static const String createShareLink = '/create_share_link';
  static const String shareLocation = '/sharing/share';

  // ─── Geofences ─────────────────────────────────────────────────────────────
  static const String addGeofence = '/add_geofence';
  static const String getGeofences = '/get_geofences';
  static const String destroyGeofence = '/destroy_geofence';

  // ─── Alerts ────────────────────────────────────────────────────────────────
  static const String getAlerts = '/get_alerts';
  static const String addAlert = '/add_alert';
  static const String editAlert = '/edit_alert';
  static const String destroyAlert = '/destroy_alert';

  // ─── Support live chat (customer <-> support) ──────────────────────────────
  // Auth: `user_api_hash` is sent as a QUERY parameter on every call.
  static const String chatSend = '/v2/customer/chat/send';
  static const String chatThread = '/v2/customer/chat/thread';

  // ─── Fuel Prices ───────────────────────────────────────────────────────────
  static const String fuelPrices = '/fuel-prices';

  // ─── Google Directions (Feature 3: phone → vehicle route) ─────────────────
  // Reuses the SAME key already in AndroidManifest.xml for the Maps SDK —
  // no new secret. Restrict this key in Google Cloud Console to your app's
  // package name + SHA-1 fingerprint, and enable Directions API for it.
  static const String googleMapsApiKey =
      'AIzaSyCLBn6OY0Z4PhHLlMGHCo-whuSpGgNQsYc';
  static const String directionsBaseUrl =
      'https://maps.googleapis.com/maps/api/directions/json';

  // ─── Google Sheet bridge (Apps Script web app) ────────────────────────────
  // Replace this with the deployed Apps Script URL created from your Google Sheet.
  // It must be published as "Anyone" or be protected by your own server-side auth.
  static const String googleSheetScriptUrl =
      'https://script.google.com/macros/s/YOUR_SCRIPT_ID/exec';

  // ─── Address search ───────────────────────────────────────────────────────
  static const String addressSearchBaseUrl =
      'https://nominatim.openstreetmap.org/search';
}
