import 'dart:io';

import 'package:flutter/material.dart';
import 'package:track_master/prefs/shared_preference_service.dart';
import 'package:track_master/services/battery_optimization_service.dart';
import 'package:track_master/utils/app_logger.dart';

/// Explains why Android may delay alerts and asks for the battery-optimization
/// exemption.
///
/// Without the exemption the OS suspends background network access and timers
/// once the phone is idle, so alerts that depend on the polling fallback stop
/// arriving until the app is opened again. The dialog is shown at most once
/// every [_repromptInterval] until the exemption is granted (or the user keeps
/// declining), and never blocks the UI flow.
class BatteryOptimizationDialog {
  BatteryOptimizationDialog._();

  static const Duration _repromptInterval = Duration(days: 7);

  /// Shows the rationale dialog when it is useful and appropriate.
  ///
  /// Safe to call from any post-frame callback: it returns immediately on
  /// non-Android platforms, when the app is already exempt, and while the
  /// re-prompt cooldown is active.
  static Future<void> maybeShow(BuildContext context) async {
    if (!Platform.isAndroid) return;

    final BatteryOptimizationService service =
        BatteryOptimizationService.instance;

    if (await service.isIgnoringBatteryOptimizations()) {
      AppLogger.d('[BatteryOptimization] App is already exempt.');
      return;
    }

    final SharedPreferenceService prefs = SharedPreferenceService.instance;
    final DateTime? lastPrompt = prefs.getBatteryOptimizationPromptAt();
    if (lastPrompt != null &&
        DateTime.now().difference(lastPrompt) < _repromptInterval) {
      return;
    }

    if (!context.mounted) return;

    // Record the prompt before showing it so a rebuild cannot queue another.
    await prefs.saveBatteryOptimizationPromptAt(DateTime.now());

    if (!context.mounted) return;

    final bool? allow = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Keep vehicle alerts reliable'),
          content: const Text(
            'Android can pause TrackMaster after the phone has been idle for '
            'a while. Allowing TrackMaster to run without battery '
            'restrictions keeps background alerts arriving on time.\n\n'
            'You can change this later in Android settings.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Allow'),
            ),
          ],
        );
      },
    );

    if (allow != true) return;

    final bool opened = await service.requestIgnoreBatteryOptimizations();
    if (opened) return;

    // Some OEM builds cannot show the exemption dialog directly.
    AppLogger.i(
      '[BatteryOptimization] System dialog unavailable — opening app settings.',
    );
    await service.openAppSettings();
  }
}
