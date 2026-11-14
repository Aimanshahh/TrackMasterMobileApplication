import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The single point of contact for all [SharedPreferences] operations.
///
/// Rules:
///  - Call [init] once at app startup (before [runApp]).
///  - No other class may import or access [SharedPreferences] directly.
///  - All methods are null-safe and never throw.
class SharedPreferenceService {
  SharedPreferenceService._();

  static final SharedPreferenceService instance = SharedPreferenceService._();

  static const String _keyApiHash = 'user_api_hash';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserId = 'user_id';
  static const String _keyBatteryOptimizationPromptAt =
      'battery_optimization_prompt_at';
  static const String _keyEventsNotifyInitialized = 'events_notify_initialized';
  static const String _keyNotifiedEventIds = 'notified_event_ids';
  static const String _keyVehicleIconPrefix = 'vehicle_icon_';
  static const String _keyLastSeenEventId = 'last_seen_event_id';
  static const String _keyLastSeenEventIdHash = 'last_seen_event_id_hash';

  // Engine stop/resume history, saved per vehicle as one JSON string.
  static const String _keyCommandHistory = 'command_history';

  // Keys owned by the background isolate. They are listed here only so the
  // logout flow can clear them together with the rest of the account state —
  // otherwise a different account would see the previous account's alerts.
  static const String _keyBackgroundSeenEventIds = 'seen_event_ids';
  static const String _keyBackgroundSeenEventIdsHash = 'seen_event_ids_hash';

  // Parking Guard per-vehicle state (one JSON map keyed by device id).
  // Owned by the Parking Guard feature and read by the background
  // isolate, so it is cleared here on logout with the rest of the
  // account state.
  static const String keyParkingGuardZones = 'parking_guard_zones';

  static const String _keyDefaultScreenIndex = 'default_screen_index';
  static const String _keyDefaultScreenDialogShown =
      'default_screen_dialog_shown';

  static const String _keyFuelAvgPrefix = 'fuel_average_';
  static const String _keyFuelTypePrefix = 'fuel_type_';

  static const String _keyPetrolPrice = 'fuel_price_petrol';
  static const String _keyDieselPrice = 'fuel_price_diesel';
  static const String _keyLpgPrice = 'fuel_price_lpg';
  static const String _keyCngPrice = 'fuel_price_cng';

  late SharedPreferences _prefs;

  /// Must be called once in [main] before [runApp].
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Reloads preferences from disk to sync across multiple isolates.
  Future<void> reload() async {
    await _prefs.reload();
  }

  // ─── Default Screen Index ──────────────────────────────────────────────────

  /// Persists the default landing screen index (0: Home, 1: Vehicles, 2: Live Map)
  Future<void> saveDefaultScreenIndex(int index) async {
    await _prefs.setInt(_keyDefaultScreenIndex, index);
  }

  /// Returns the saved default screen index, or 0 (Home) if not set.
  int getDefaultScreenIndex() {
    return _prefs.getInt(_keyDefaultScreenIndex) ?? 0;
  }

  /// Checks if a default screen index has been explicitly selected.
  bool get hasDefaultScreenIndex => _prefs.containsKey(_keyDefaultScreenIndex);

  // ─── Default Screen Dialog Shown ──────────────────────────────────────────

  /// Persists whether the default screen selection dialog has been shown.
  Future<void> setDefaultScreenDialogShown(bool value) async {
    await _prefs.setBool(_keyDefaultScreenDialogShown, value);
  }

  /// Returns true if the default screen selection dialog was already shown.
  bool get isDefaultScreenDialogShown =>
      _prefs.getBool(_keyDefaultScreenDialogShown) ?? false;

  // ─── user_api_hash ────────────────────────────────────────────────────────

  /// Persists the [user_api_hash] returned by the login API.
  Future<void> saveApiHash(String hash) async {
    await _prefs.setString(_keyApiHash, hash);
  }

  /// Returns the stored [user_api_hash], or `null` if not yet saved.
  String? getApiHash() => _prefs.getString(_keyApiHash);

  // ─── User Profile ─────────────────────────────────────────────────────────

  /// Persists the user name.
  Future<void> saveUserName(String name) async {
    await _prefs.setString(_keyUserName, name);
  }

  /// Returns the stored user name.
  String? getUserName() => _prefs.getString(_keyUserName);

  /// Persists the user email.
  Future<void> saveUserEmail(String email) async {
    await _prefs.setString(_keyUserEmail, email);
  }

  /// Returns the stored user email.
  String? getUserEmail() => _prefs.getString(_keyUserEmail);

  /// Persists the numeric user id used to register the FCM token.
  Future<void> saveUserId(int id) async {
    await _prefs.setInt(_keyUserId, id);
  }

  /// Returns the stored user id, or `null` when it is not known yet.
  int? getUserId() => _prefs.getInt(_keyUserId);

  /// When the battery-optimization rationale was last shown to the user.
  DateTime? getBatteryOptimizationPromptAt() {
    final int? millis = _prefs.getInt(_keyBatteryOptimizationPromptAt);
    if (millis == null || millis <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  /// Persists the moment the battery-optimization rationale was shown.
  Future<void> saveBatteryOptimizationPromptAt(DateTime value) async {
    await _prefs.setInt(
      _keyBatteryOptimizationPromptAt,
      value.millisecondsSinceEpoch,
    );
  }

  /// Clears the stored [user_api_hash] and user data (call on logout).
  ///
  /// Also clears every "already seen" alert watermark. Those watermarks are
  /// account-specific; leaving them behind makes the next account's alerts
  /// look brand new, which is what caused the burst of old notifications on
  /// the next login. The engine command history is cleared too, because it
  /// belongs to the account's vehicles.
  Future<void> removeApiHash() async {
    await _prefs.remove(_keyApiHash);
    await _prefs.remove(_keyUserName);
    await _prefs.remove(_keyUserEmail);
    await _prefs.remove(_keyUserId);
    // Cross-pipeline dedupe ids and the catch-up marker belong to the
    // account, otherwise the next user could never see colliding event ids.
    await _prefs.remove(_keyNotifiedEventIds);
    await _prefs.remove(_keyEventsNotifyInitialized);
    await _prefs.remove(_keyDefaultScreenIndex);
    await _prefs.remove(_keyLastSeenEventId);
    await _prefs.remove(_keyLastSeenEventIdHash);
    await _prefs.remove(_keyBackgroundSeenEventIds);
    await _prefs.remove(_keyBackgroundSeenEventIdsHash);
    await _prefs.remove(keyParkingGuardZones);
    await _prefs.remove(_keyCommandHistory);
  }

  /// Returns `true` if a hash has been saved (user is logged in).
  bool get isLoggedIn => getApiHash() != null;

  // ─── Vehicle Icon (per-device) ─────────────────────────────────────────────

  /// Persists the locally chosen icon type for [deviceId].
  Future<void> saveVehicleIcon(int deviceId, String iconType) async {
    await _prefs.setString('$_keyVehicleIconPrefix$deviceId', iconType);
  }

  /// Returns the locally stored icon type for [deviceId], or `null` if not set.
  String? getVehicleIcon(int deviceId) =>
      _prefs.getString('$_keyVehicleIconPrefix$deviceId');

  // ─── Last Seen Event (prevents duplicate alert popups) ────────────────────

  Future<void> saveLastSeenEventId(int id) async {
    await _prefs.setInt(_keyLastSeenEventId, id);
  }

  int getLastSeenEventId() => _prefs.getInt(_keyLastSeenEventId) ?? 0;

  /// The [user_api_hash] the stored last-seen watermark belongs to.
  /// A mismatch means the account changed, so the watermark must be reset.
  String? getLastSeenEventIdHash() => _prefs.getString(_keyLastSeenEventIdHash);

  Future<void> saveLastSeenEventIdHash(String hash) async {
    await _prefs.setString(_keyLastSeenEventIdHash, hash);
  }

  // ─── Engine Command History (per vehicle) ─────────────────────────────────

  /// Returns the saved engine command history as a JSON string, or `null`.
  String? getCommandHistoryJson() => _prefs.getString(_keyCommandHistory);

  /// Saves the engine command history (a JSON string built by CommandsProvider).
  Future<void> saveCommandHistoryJson(String json) async {
    await _prefs.setString(_keyCommandHistory, json);
  }

  // ─── Parking Guard State (per vehicle) ───────────────────────────────────

  /// Decodes the Parking Guard store. Pure function — safe to call from the
  /// background isolate without [init].
  static Map<String, dynamic> decodeParkingGuardStore(String? json) {
    final Map<String, dynamic> zones = <String, dynamic>{};
    final Map<String, dynamic> pending = <String, dynamic>{};

    if (json == null || json.isEmpty) {
      return <String, dynamic>{'zones': zones, 'pendingDelete': pending};
    }

    try {
      final dynamic decoded = jsonDecode(json);
      if (decoded is Map) {
        final dynamic rawZones = decoded['zones'];
        if (rawZones is Map) {
          rawZones.forEach((key, value) {
            if (value is Map) {
              zones[key.toString()] = Map<String, dynamic>.from(value);
            }
          });
        }
        final dynamic rawPending = decoded['pendingDelete'];
        if (rawPending is Map) {
          rawPending.forEach((key, value) {
            pending[key.toString()] = value;
          });
        }
      }
    } catch (_) {
      // Corrupt store: fall back to empty.
    }

    return <String, dynamic>{'zones': zones, 'pendingDelete': pending};
  }

  static String encodeParkingGuardStore(Map<String, dynamic> store) =>
      jsonEncode(store);

  String? getParkingGuardZonesJson() => _prefs.getString(keyParkingGuardZones);

  Future<void> saveParkingGuardZonesJson(String json) async {
    await _prefs.setString(keyParkingGuardZones, json);
  }

  // ─── Notification Settings

  static const String keyNotificationsEnabled =
      'settings_notifications_enabled';
  static const String keyVibrateEnabled = 'settings_vibrate_enabled';
  static const String keySoundEnabled = 'settings_sound_enabled';
  static const String keyIgnitionAlertEnabled =
      'settings_ignition_alert_enabled';
  static const String keyVoiceAssistanceEnabled =
      'settings_voice_assistance_enabled';
  static const String keyParkedAlertEnabled = 'settings_parked_alert_enabled';
  static const String keyParkedAlertMinutes = 'settings_parked_alert_minutes';
  static const String keySafeParkingAlertEnabled =
      'settings_safe_parking_alert_enabled';
  static const String keySafeParkingAlertMinutes =
      'settings_safe_parking_alert_minutes';
  static const String keyOfflineAlertEnabled = 'settings_offline_alert_enabled';
  static const String keyOfflineAlertMinutes = 'settings_offline_alert_minutes';
  static const String keySelectedLanguage = 'settings_selected_language';

  bool getNotificationsEnabled() {
    final val = _prefs.get(keyNotificationsEnabled);
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    return true;
  }

  Future<void> saveNotificationsEnabled(bool value) async =>
      await _prefs.setBool(keyNotificationsEnabled, value);

  bool getVibrateEnabled() {
    final val = _prefs.get(keyVibrateEnabled);
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    return true;
  }

  Future<void> saveVibrateEnabled(bool value) async =>
      await _prefs.setBool(keyVibrateEnabled, value);

  bool getSoundEnabled() {
    final val = _prefs.get(keySoundEnabled);
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    return true;
  }

  Future<void> saveSoundEnabled(bool value) async =>
      await _prefs.setBool(keySoundEnabled, value);

  bool getIgnitionAlertEnabled() {
    final val = _prefs.get(keyIgnitionAlertEnabled);
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    return true;
  }

  Future<void> saveIgnitionAlertEnabled(bool value) async =>
      await _prefs.setBool(keyIgnitionAlertEnabled, value);

  bool getVoiceAssistanceEnabled() {
    final val = _prefs.get(keyVoiceAssistanceEnabled);
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    // Default ON — voice warning should work without manual setup in Settings.
    return true;
  }

  Future<void> saveVoiceAssistanceEnabled(bool value) async =>
      await _prefs.setBool(keyVoiceAssistanceEnabled, value);

  bool getParkedAlertEnabled() => _prefs.getBool(keyParkedAlertEnabled) ?? true;
  Future<void> saveParkedAlertEnabled(bool value) async =>
      await _prefs.setBool(keyParkedAlertEnabled, value);

  int getParkedAlertMinutes() => _prefs.getInt(keyParkedAlertMinutes) ?? 15;
  Future<void> saveParkedAlertMinutes(int value) async =>
      await _prefs.setInt(keyParkedAlertMinutes, value);

  bool getSafeParkingAlertEnabled() =>
      _prefs.getBool(keySafeParkingAlertEnabled) ?? false;
  Future<void> saveSafeParkingAlertEnabled(bool value) async =>
      await _prefs.setBool(keySafeParkingAlertEnabled, value);

  int getSafeParkingAlertMinutes() =>
      _prefs.getInt(keySafeParkingAlertMinutes) ?? 15;
  Future<void> saveSafeParkingAlertMinutes(int value) async =>
      await _prefs.setInt(keySafeParkingAlertMinutes, value);

  bool getOfflineAlertEnabled() =>
      _prefs.getBool(keyOfflineAlertEnabled) ?? true;
  Future<void> saveOfflineAlertEnabled(bool value) async =>
      await _prefs.setBool(keyOfflineAlertEnabled, value);

  int getOfflineAlertMinutes() => _prefs.getInt(keyOfflineAlertMinutes) ?? 15;
  Future<void> saveOfflineAlertMinutes(int value) async =>
      await _prefs.setInt(keyOfflineAlertMinutes, value);

  String getSelectedLanguage() =>
      _prefs.getString(keySelectedLanguage) ?? 'English';
  Future<void> saveSelectedLanguage(String value) async =>
      await _prefs.setString(keySelectedLanguage, value);

  // ─── Fuel Average & Type (per-device) ──────────────────────────────────────
  Future<void> saveFuelAverage(int deviceId, double average) async {
    await _prefs.setDouble('$_keyFuelAvgPrefix$deviceId', average);
  }

  double getFuelAverage(int deviceId) {
    return _prefs.getDouble('$_keyFuelAvgPrefix$deviceId') ?? 12.0;
  }

  Future<void> saveFuelType(int deviceId, String fuelType) async {
    await _prefs.setString('$_keyFuelTypePrefix$deviceId', fuelType);
  }

  String getFuelType(int deviceId) {
    return _prefs.getString('$_keyFuelTypePrefix$deviceId') ?? 'Petrol';
  }

  // ─── Fuel Prices (Global Cache) ──────────────────────────────────────────
  Future<void> saveCachedPetrolPrice(double val) async =>
      await _prefs.setDouble(_keyPetrolPrice, val);
  double getCachedPetrolPrice() => _prefs.getDouble(_keyPetrolPrice) ?? 270.0;

  Future<void> saveCachedDieselPrice(double val) async =>
      await _prefs.setDouble(_keyDieselPrice, val);
  double getCachedDieselPrice() => _prefs.getDouble(_keyDieselPrice) ?? 270.0;

  Future<void> saveCachedLpgPrice(double val) async =>
      await _prefs.setDouble(_keyLpgPrice, val);
  double getCachedLpgPrice() => _prefs.getDouble(_keyLpgPrice) ?? 270.0;

  Future<void> saveCachedCngPrice(double val) async =>
      await _prefs.setDouble(_keyCngPrice, val);
  double getCachedCngPrice() => _prefs.getDouble(_keyCngPrice) ?? 270.0;
}
