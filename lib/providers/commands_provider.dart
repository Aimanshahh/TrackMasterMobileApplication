import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/utils/app_logger.dart';

class CommandItem {
  final String status;
  final String time;
  final bool isStop;

  /// When the command was confirmed. Null only for items created by old code.
  final DateTime? timestamp;

  CommandItem({
    required this.status,
    required this.time,
    required this.isStop,
    this.timestamp,
  });

  factory CommandItem.fromTimestamp({
    required bool isStop,
    required DateTime timestamp,
  }) {
    return CommandItem(
      status: isStop ? 'Stopped' : 'Resumed',
      time: _formatCommandTime(timestamp),
      isStop: isStop,
      timestamp: timestamp,
    );
  }
}

/// "02:45 pm" for today, "30 Sep, 02:45 pm" for earlier days.
String _formatCommandTime(DateTime t) {
  final int hour12 = t.hour == 0 ? 12 : (t.hour > 12 ? t.hour - 12 : t.hour);
  final String minute = t.minute.toString().padLeft(2, '0');
  final String period = t.hour >= 12 ? 'pm' : 'am';
  final String clock = '${hour12.toString().padLeft(2, '0')}:$minute $period';

  final DateTime now = DateTime.now();
  final bool isToday =
      t.year == now.year && t.month == now.month && t.day == now.day;
  if (isToday) return clock;

  const List<String> months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${t.day} ${months[t.month - 1]}, $clock';
}

/// Real engine-command history, kept per vehicle.
///
/// An entry is added only after a command actually succeeds (the screen calls
/// [stopEngine] / [resumeEngine] when `sendDirectLockUnlock` returns true).
/// Entries are saved on the phone, so they survive closing the app, and are
/// cleared on logout together with the rest of the account data.
class CommandsProvider extends ChangeNotifier {
  static const int _maxPerVehicle = 50;

  final Map<String, List<CommandItem>> _byVehicle = {};
  bool _loaded = false;
  String? _loadedForHash;

  /// History for one vehicle, newest first. Empty when nothing was sent yet.
  List<CommandItem> historyFor(Object? vehicleId) {
    if (vehicleId == null) return const <CommandItem>[];
    _ensureLoaded();
    return List<CommandItem>.unmodifiable(
      _byVehicle[vehicleId.toString()] ?? const <CommandItem>[],
    );
  }

  void stopEngine(Object? vehicleId) => _record(vehicleId, true);

  void resumeEngine(Object? vehicleId) => _record(vehicleId, false);

  void _record(Object? vehicleId, bool isStop) {
    if (vehicleId == null) return;
    _ensureLoaded();

    final List<CommandItem> list = _byVehicle.putIfAbsent(
      vehicleId.toString(),
      () => <CommandItem>[],
    );

    list.insert(
      0,
      CommandItem.fromTimestamp(isStop: isStop, timestamp: DateTime.now()),
    );
    if (list.length > _maxPerVehicle) {
      list.removeRange(_maxPerVehicle, list.length);
    }

    _persist();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------

  /// Loads from disk once, and again if the signed-in account changed.
  void _ensureLoaded() {
    final prefs = SharedPreferenceService.instance;

    String? hash;
    try {
      hash = prefs.getApiHash();
    } catch (_) {
      return; // preferences not ready yet; try again on the next call
    }

    if (_loaded && _loadedForHash == hash) return;

    _byVehicle.clear();
    _loaded = true;
    _loadedForHash = hash;

    try {
      final String? raw = prefs.getCommandHistoryJson();
      if (raw == null || raw.isEmpty) return;

      final dynamic decoded = jsonDecode(raw);
      if (decoded is! Map) return;

      decoded.forEach((key, value) {
        if (value is! List) return;

        final List<CommandItem> items = [];
        for (final dynamic entry in value) {
          if (entry is! Map) continue;
          final dynamic ms = entry['t'];
          final dynamic stop = entry['s'];
          if (ms is! int || stop is! bool) continue;

          items.add(
            CommandItem.fromTimestamp(
              isStop: stop,
              timestamp: DateTime.fromMillisecondsSinceEpoch(ms),
            ),
          );
        }
        _byVehicle[key.toString()] = items;
      });
    } catch (e) {
      AppLogger.e('[CommandsProvider] Failed to load history: $e');
    }
  }

  void _persist() {
    try {
      final Map<String, dynamic> out = {};
      _byVehicle.forEach((key, items) {
        out[key] = items
            .where((i) => i.timestamp != null)
            .map((i) => <String, dynamic>{
                  's': i.isStop,
                  't': i.timestamp!.millisecondsSinceEpoch,
                })
            .toList();
      });
      SharedPreferenceService.instance.saveCommandHistoryJson(jsonEncode(out));
    } catch (e) {
      AppLogger.e('[CommandsProvider] Failed to save history: $e');
    }
  }
}