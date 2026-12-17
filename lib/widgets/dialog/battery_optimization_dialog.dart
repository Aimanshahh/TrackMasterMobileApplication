import 'dart:io';

import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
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
      builder: (BuildContext dialogContext) => const _BatteryDialogView(),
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

/// App-themed content for the battery-optimization prompt
/// (matches the logout dialog: white card, red icon badge, gradient button).
class _BatteryDialogView extends StatelessWidget {
  const _BatteryDialogView();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.kWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.kPrimary.withValues(alpha: 0.08),
              ),
              child: const Icon(
                Icons.notifications_active_rounded,
                color: AppColors.kPrimary,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Keep vehicle alerts reliable',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.kBlack,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Android can pause TrackMaster when your phone has been idle. '
              'Allowing it to run without battery restrictions keeps your '
              'vehicle alerts arriving on time.\n\n'
              'You can change this later in Android settings.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: AppColors.kborderGrey,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: ZoomTapWidget(
                    onTap: () => Navigator.of(context).pop(false),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.kWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.kborderGrey.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'Not now',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.kBlack,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ZoomTapWidget(
                    onTap: () => Navigator.of(context).pop(true),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: AppColors.kHeaderGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.kPrimary.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Allow',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.kWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
