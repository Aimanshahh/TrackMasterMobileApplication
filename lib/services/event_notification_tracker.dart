import 'package:shared_preferences/shared_preferences.dart';

/// Cross-isolate guard that makes a vehicle event visible exactly once.
///
/// The app has two producers of alerts for the same event: FCM (primary) and
/// the 15s `/get_events` poll in the background service (fallback). Without a
/// shared record both can post a notification for the same event id. The id
/// set lives in [SharedPreferences] because the FCM background isolate, the
/// foreground service isolate and the UI isolate are separate.
class EventNotificationTracker {
  EventNotificationTracker._();

  static const String _key = 'notified_event_ids';

  /// Bounded so the preference can never grow without limit.
  static const int _maxEntries = 500;

  /// Claims [eventId] for display.
  ///
  /// Returns `true` the first time an id is claimed and `false` when it was
  /// already shown by the other pipeline. On any storage error it returns
  /// `true`: a duplicate notification is better than a missed alert.
  static Future<bool> claim(int eventId) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      final List<String> ids = prefs.getStringList(_key) ?? <String>[];
      final String id = eventId.toString();

      if (ids.contains(id)) return false;

      ids.add(id);
      if (ids.length > _maxEntries) {
        ids.removeRange(0, ids.length - _maxEntries);
      }
      await prefs.setStringList(_key, ids);
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Releases a claim after the notification could not be displayed, so the
  /// other pipeline (or the next poll) can retry it.
  static Future<void> release(int eventId) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      final List<String> ids = prefs.getStringList(_key) ?? <String>[];
      if (ids.remove(eventId.toString())) {
        await prefs.setStringList(_key, ids);
      }
    } catch (_) {
      // Best effort only; the id will age out of the bounded list.
    }
  }
}
