import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';
import 'package:track_master/constants/app_formatter.dart';

/// Helper to format timestamps into relative "time ago" strings.
class TimeAgoHelper {
  /// Converts a date string (e.g., "2026-06-25 14:56:02") to a "time ago" string.
  static String format(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return '';

    DateTime? dateTime = AppFormatter.parseUtcToLocal(timestamp);
    if (dateTime == null) return timestamp;

    final DateTime now = DateTime.now();
    final Duration difference = now.difference(dateTime);

    if (difference.isNegative) {
      return 'time.just_now'.tr();
    }

    if (difference.inSeconds < 10) {
      return 'time.just_now'.tr();
    } else if (difference.inSeconds < 60) {
      return 'time.seconds_ago'.tr(args: [difference.inSeconds.toString()]);
    } else if (difference.inMinutes < 60) {
      final int mins = difference.inMinutes;
      return mins == 1
          ? 'time.minute_ago'.tr()
          : 'time.minutes_ago'.tr(args: [mins.toString()]);
    } else if (difference.inHours < 24) {
      final int hours = difference.inHours;
      return hours == 1
          ? 'time.hour_ago'.tr()
          : 'time.hours_ago'.tr(args: [hours.toString()]);
    } else if (difference.inDays < 7) {
      final int days = difference.inDays;
      return days == 1
          ? 'time.day_ago'.tr()
          : 'time.days_ago'.tr(args: [days.toString()]);
    } else {
      return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
    }
  }

  /// Converts a date string (e.g., "2026-06-25 14:56:02") to a clean, decent datetime format.
  static String formatDecent(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return '';

    DateTime? dateTime = AppFormatter.parseUtcToLocal(timestamp);
    if (dateTime == null) return timestamp;

    final DateTime now = DateTime.now();

    // Check if it's today
    if (dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day) {
      return '${'time.today'.tr()} • ${DateFormat('hh:mm a').format(dateTime)}';
    }

    // Check if it's yesterday
    final DateTime yesterday = now.subtract(const Duration(days: 1));
    if (dateTime.year == yesterday.year &&
        dateTime.month == yesterday.month &&
        dateTime.day == yesterday.day) {
      return '${'time.yesterday'.tr()} • ${DateFormat('hh:mm a').format(dateTime)}';
    }

    // Otherwise show date and month
    if (dateTime.year == now.year) {
      return DateFormat('dd MMM • hh:mm a').format(dateTime);
    }

    // If different year, show full year
    return DateFormat('dd MMM yyyy • hh:mm a').format(dateTime);
  }
}
