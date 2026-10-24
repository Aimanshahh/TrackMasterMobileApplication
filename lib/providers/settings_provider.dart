import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/register_complaint/screen.dart';
import 'package:track_master/screens/buy_tracker/screen.dart';

class SettingsProvider extends ChangeNotifier {
  bool _vibrateEnabled = true;
  bool _soundEnabled = true;
  bool _ignitionAlertEnabled = true;
  bool _voiceAssistanceEnabled = false;
  String _selectedLanguage = 'English';
  bool _notificationsEnabled = true;
  bool _parkedAlertEnabled = true;
  int _parkedAlertMinutes = 15;
  bool _safeParkingAlertEnabled = false;
  int _safeParkingAlertMinutes = 15;
  bool _offlineAlertEnabled = true;
  int _offlineAlertMinutes = 15;

  SettingsProvider() {
    _loadSettings();
  }
  void _loadSettings() {
    final prefs = SharedPreferenceService.instance;
    _notificationsEnabled = prefs.getNotificationsEnabled();
    _vibrateEnabled = prefs.getVibrateEnabled();
    _soundEnabled = prefs.getSoundEnabled();
    _ignitionAlertEnabled = prefs.getIgnitionAlertEnabled();
    _voiceAssistanceEnabled = prefs.getVoiceAssistanceEnabled();
    _parkedAlertEnabled = prefs.getParkedAlertEnabled();
    _parkedAlertMinutes = prefs.getParkedAlertMinutes();
    _safeParkingAlertEnabled = prefs.getSafeParkingAlertEnabled();
    _safeParkingAlertMinutes = prefs.getSafeParkingAlertMinutes();
    _offlineAlertEnabled = prefs.getOfflineAlertEnabled();
    _offlineAlertMinutes = prefs.getOfflineAlertMinutes();
    _selectedLanguage = prefs.getSelectedLanguage();
  }

  void _sendSettingToBackground(String key, dynamic value) {
    try {
      FlutterBackgroundService().invoke('updateSetting', {
        'key': key,
        'value': value,
      });
    } catch (_) {}
  }

  bool get vibrateEnabled => _vibrateEnabled;
  bool get soundEnabled => _soundEnabled;
  bool get ignitionAlertEnabled => _ignitionAlertEnabled;
  bool get voiceAssistanceEnabled => _voiceAssistanceEnabled;
  String get selectedLanguage => _selectedLanguage;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get parkedAlertEnabled => _parkedAlertEnabled;
  int get parkedAlertMinutes => _parkedAlertMinutes;
  bool get safeParkingAlertEnabled => _safeParkingAlertEnabled;
  int get safeParkingAlertMinutes => _safeParkingAlertMinutes;
  bool get offlineAlertEnabled => _offlineAlertEnabled;
  int get offlineAlertMinutes => _offlineAlertMinutes;

  Future<void> toggleNotifications(bool value) async {
    _notificationsEnabled = value;
    await SharedPreferenceService.instance.saveNotificationsEnabled(value);
    _sendSettingToBackground('settings_notifications_enabled', value);
    notifyListeners();
  }

  Future<void> toggleVibrate(bool value) async {
    _vibrateEnabled = value;
    await SharedPreferenceService.instance.saveVibrateEnabled(value);
    _sendSettingToBackground('settings_vibrate_enabled', value);
    notifyListeners();
  }

  Future<void> toggleSound(bool value) async {
    _soundEnabled = value;
    await SharedPreferenceService.instance.saveSoundEnabled(value);
    _sendSettingToBackground('settings_sound_enabled', value);
    notifyListeners();
  }

  Future<void> toggleIgnitionAlert(bool value) async {
    _ignitionAlertEnabled = value;
    await SharedPreferenceService.instance.saveIgnitionAlertEnabled(value);
    _sendSettingToBackground('settings_ignition_alert_enabled', value);
    notifyListeners();
  }

  Future<void> toggleVoiceAssistance(bool value) async {
    _voiceAssistanceEnabled = value;
    await SharedPreferenceService.instance.saveVoiceAssistanceEnabled(value);
    _sendSettingToBackground('settings_voice_assistance_enabled', value);
    if (!value) {
      try {
        await FlutterTts().stop();
      } catch (_) {}
    }
    notifyListeners();
  }

  void setLanguage(BuildContext context, String lang) {
    _selectedLanguage = lang;
    SharedPreferenceService.instance.saveSelectedLanguage(lang);
    // Switch EasyLocalization locale
    final locale = _langToLocale(lang);
    EasyLocalization.of(context)?.setLocale(locale);
    notifyListeners();
  }

  /// Maps a language name string to its [Locale].
  Locale _langToLocale(String lang) {
    switch (lang.toLowerCase()) {
      case 'urdu':
        return const Locale('ur');
      case 'pashto':
      case 'pushto':
        return const Locale('ps');
      case 'punjabi':
        return const Locale('pa');
      case 'english':
      default:
        return const Locale('en');
    }
  }

  void toggleParkedAlert(bool value) {
    _parkedAlertEnabled = value;
    SharedPreferenceService.instance.saveParkedAlertEnabled(value);
    notifyListeners();
  }

  void setParkedAlertMinutes(int value) {
    _parkedAlertMinutes = value;
    SharedPreferenceService.instance.saveParkedAlertMinutes(value);
    notifyListeners();
  }

  void toggleSafeParkingAlert(bool value) {
    _safeParkingAlertEnabled = value;
    SharedPreferenceService.instance.saveSafeParkingAlertEnabled(value);
    notifyListeners();
  }

  void setSafeParkingAlertMinutes(int value) {
    _safeParkingAlertMinutes = value;
    SharedPreferenceService.instance.saveSafeParkingAlertMinutes(value);
    notifyListeners();
  }

  void toggleOfflineAlert(bool value) {
    _offlineAlertEnabled = value;
    SharedPreferenceService.instance.saveOfflineAlertEnabled(value);
    notifyListeners();
  }

  void setOfflineAlertMinutes(int value) {
    _offlineAlertMinutes = value;
    SharedPreferenceService.instance.saveOfflineAlertMinutes(value);
    notifyListeners();
  }

  int _expandedFaqIndex = -1;
  int get expandedFaqIndex => _expandedFaqIndex;

  void toggleFaq(int index) {
    if (_expandedFaqIndex == index) {
      _expandedFaqIndex = -1;
    } else {
      _expandedFaqIndex = index;
    }
    notifyListeners();
  }

  void logout() {
    // Perform logout actions or state cleanup here
    debugPrint('User logged out.');
  }

  /// Navigates to the native Register Complaint screen.
  Future<void> launchComplaintForm(BuildContext context) async {
    Nav.to(const RegisterComplaintScreen());
  }

  /// Navigates to the native Buy New Tracker screen.
  Future<void> launchBuyTrackerForm(BuildContext context) async {
    Nav.to(const BuyTrackerScreen());
  }
}
