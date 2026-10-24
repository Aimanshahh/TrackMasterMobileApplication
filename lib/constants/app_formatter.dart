import 'package:intl/intl.dart';

/// Centralized formatting utilities for the entire app.
///
/// Rules:
///  - All date/time/number formatting lives here.
///  - No other class may import [DateFormat] or [intl] directly.
///  - All methods are static and null-safe — never throw.
class AppFormatter {
  AppFormatter._();

  static final DateFormat _deviceTimeFormat =
      DateFormat('dd MMM yyyy • hh:mm a');

  static final DateFormat _timeOnlyFormat = DateFormat('hh:mm a');

  /// Parses a device timestamp string from the GPSWOX server.
  ///
  /// GPSWOX `device_time` / `server_time` fields are already in the server's
  /// configured timezone (e.g. PKT UTC+5), NOT in UTC. Appending a 'Z' and
  /// calling `.toLocal()` would incorrectly add an extra +5 hours, causing
  /// times to appear ~5 hours ahead. We therefore parse the string as a naive
  /// local DateTime (no 'Z' suffix) so no additional offset is applied.
  ///
  /// If the string already carries an explicit offset ('+05:00' / 'Z'), we
  /// honour that offset and still convert to the device's local time.
  static DateTime? parseUtcToLocal(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    String clean = raw.trim();
    if (clean.toLowerCase() == 'expired') return null;

    // Normalise space separator → 'T' so DateTime.parse can handle both
    // "yyyy-MM-dd HH:mm:ss" and "yyyy-MM-ddTHH:mm:ss" formats.
    if (clean.contains(' ') &&
        !clean.endsWith('Z') &&
        !clean.contains('+') &&
        !clean.contains(RegExp(r'T\d{2}:\d{2}'))) {
      clean = clean.replaceFirst(' ', 'T');
    }

    // If the string already has an explicit UTC/offset marker, parse normally
    // and convert to local.
    if (clean.endsWith('Z') ||
        clean.contains('+') ||
        clean.contains(RegExp(r'-[0-9]{2}:[0-9]{2}$'))) {
      try {
        return DateTime.parse(clean).toLocal();
      } catch (_) {
        try {
          return DateTime.parse(raw).toLocal();
        } catch (_) {
          return null;
        }
      }
    }

    // No timezone info — treat as local time (already in device/server TZ).
    try {
      return DateTime.parse(clean);
    } catch (_) {
      try {
        return DateTime.parse(raw);
      } catch (_) {
        return null;
      }
    }
  }

  // ─── Device timestamp ──────────────────────────────────────────────────────

  /// Formats a raw timestamp string to time-only format.
  static String formatTimeOnly(String? raw) {
    if (raw == null ||
        raw.trim().isEmpty ||
        raw.trim().toLowerCase() == 'expired') return 'No data';
    try {
      final DateTime? dt = parseUtcToLocal(raw);
      if (dt == null) return 'No data';
      return _timeOnlyFormat.format(dt);
    } catch (_) {
      return 'No data';
    }
  }

  /// Formats a raw GPSWOX device timestamp string to Date:dd/MM/yyyy.
  static String formatDeviceDate(String? raw) {
    if (raw == null ||
        raw.trim().isEmpty ||
        raw.trim().toLowerCase() == 'expired') {
      return 'Date: -';
    }
    try {
      final DateTime? dt = parseUtcToLocal(raw);
      if (dt == null) return 'Date: -';
      return 'Date:${DateFormat('dd/MM/yyyy').format(dt)}';
    } catch (_) {
      return 'Date: -';
    }
  }

  /// Formats a raw GPSWOX device timestamp string into a human-readable label.
  ///
  /// Accepts `device_time` or `server_time` from [DeviceDataModel].
  ///
  /// Example output: `"23 Jun 2026 • 08:51 PM"`
  ///
  /// Returns `"No data"` if [raw] is null, empty, or unparseable.
  static String formatDeviceTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'No data';
    if (raw.trim().toLowerCase() == 'expired') return 'Expired';
    try {
      final DateTime? dt = parseUtcToLocal(raw);
      if (dt == null) return 'No data';
      return _deviceTimeFormat.format(dt);
    } catch (_) {
      return 'No data';
    }
  }

  // ─── Speed ────────────────────────────────────────────────────────────────

  /// Formats speed as `"32 KPH"` using the device's distance unit.
  ///
  /// Returns `"0 KPH"` if [speed] is null.
  static String formatSpeed(double? speed, String? unit) {
    final int rounded = (speed ?? 0).round();
    final String label =
        (unit?.toUpperCase().isNotEmpty == true) ? unit!.toUpperCase() : 'KPH';
    return '$rounded $label';
  }
}
