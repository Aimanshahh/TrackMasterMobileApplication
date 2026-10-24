import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/utils/app_logger.dart';

/// One vehicle that needs renewal. Build these from your existing
/// expiry/renewal data (the same list the "Renewal Required" dialog uses).
class RenewalItem {
  const RenewalItem({
    required this.name,
    required this.isExpired,
    this.daysLeft,
  });

  /// Vehicle name/plate as shown in the dialog (e.g. "AYM-118").
  final String name;

  /// True when the validity has already ended.
  final bool isExpired;

  /// Days remaining (ignored when [isExpired] is true).
  final int? daysLeft;
}

/// Shows a notification and speaks a renewal reminder when the app opens.
///
/// Call [announce] right where the "Renewal Required" dialog is shown.
/// It runs at most once per app launch and never blocks the dialog.
class RenewalReminderService {
  RenewalReminderService._();

  static final RenewalReminderService instance = RenewalReminderService._();

  static const int _notificationId = 77001; // fixed id: a new one replaces the old
  static const String _channelId = 'renewal_reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final FlutterTts _tts = FlutterTts();

  bool _ready = false;
  bool _announcedThisLaunch = false;
  bool _stopRequested = false;

  Future<void> _ensureReady() async {
    if (_ready) return;

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            'Renewal Reminders',
            description: 'Reminders when a vehicle needs renewal',
            importance: Importance.high,
          ),
        );

    try {
      await _tts.setEngine('com.google.android.tts');
    } catch (_) {}
    try {
      await _tts.setLanguage('en-US');
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}

    _ready = true;
  }

  /// Fire-and-forget: do NOT await this before showing the dialog.
  Future<void> announce(List<RenewalItem> items) async {
    if (items.isEmpty || _announcedThisLaunch) return;
    _announcedThisLaunch = true;

    try {
      await _ensureReady();

      final prefs = SharedPreferenceService.instance;
      await prefs.reload();

      final String body = _notificationBody(items);

      // ---- Notification (respects the app's notifications switch) ----
      if (prefs.getNotificationsEnabled()) {
        await _plugin.show(
          _notificationId,
          'Renewal Required',
          body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              'Renewal Reminders',
              channelDescription: 'Reminders when a vehicle needs renewal',
              importance: Importance.high,
              priority: Priority.high,
              styleInformation: BigTextStyleInformation(body),
            ),
            iOS: const DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
        );
      }

      // ---- Voice (respects the voice assistance switch) ----
      // Skipped if the user already tapped Later / Renew before it started.
      if (prefs.getVoiceAssistanceEnabled() && !_stopRequested) {
        await _tts.speak(_speechText(items));
      }
    } catch (e) {
      AppLogger.e('[RenewalReminder] Failed to announce: $e');
    }
  }

  /// Stops any speech in progress (e.g. when the user taps "Renew Now").
  Future<void> stopSpeaking() async {
    _stopRequested = true;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Text builders
  // ---------------------------------------------------------------------------

  String _notificationBody(List<RenewalItem> items) {
    if (items.length == 1) {
      final i = items.first;
      return i.isExpired
          ? '${i.name} has expired. Renew to continue real-time tracking.'
          : '${i.name} expires ${_whenText(i.daysLeft)}. '
              'Renew to continue real-time tracking.';
    }

    final lines = items.map((i) {
      return i.isExpired
          ? '${i.name} (expired)'
          : '${i.name} (${_daysText(i.daysLeft)} left)';
    }).join(', ');

    return '${items.length} vehicles need renewal: $lines.';
  }

  String _speechText(List<RenewalItem> items) {
    final parts = items.map((i) {
      // "AYM-118" would be read as "AYM minus 118"; spaces read naturally.
      final spoken = i.name.replaceAll('-', ' ');
      return i.isExpired
          ? '$spoken has expired.'
          : '$spoken expires ${_whenText(i.daysLeft)}.';
    }).join(' ');

    return 'Renewal required. $parts '
        'Please renew to continue real-time tracking.';
  }

  String _whenText(int? days) {
    if (days == null) return 'soon';
    if (days <= 0) return 'today';
    return 'in ${_daysText(days)}';
  }

  String _daysText(int? days) {
    if (days == null) return 'a few days';
    return days == 1 ? '1 day' : '$days days';
  }
}