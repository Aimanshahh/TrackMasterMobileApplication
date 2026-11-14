import 'dart:io';

import 'package:flutter/services.dart';
import 'package:track_master/utils/app_logger.dart';

/// Manages the Android battery-optimization exemption.
///
/// Background work (including the `specialUse` foreground service that polls
/// vehicle events) is still suspended by Doze and App Standby unless the user
/// exempts the app. This wrapper performs the check and opens the system
/// dialog that grants the exemption.
///
/// Every method degrades to a safe default when the platform channel is
/// unavailable, so the app can never crash because of this feature.
class BatteryOptimizationService {
  BatteryOptimizationService._();

  static final BatteryOptimizationService instance =
      BatteryOptimizationService._();

  static const MethodChannel _channel =
      MethodChannel('com.tiecodes.track_master/battery_optimization');

  /// `true` when the OS will let the app run background work normally.
  ///
  /// Returns `true` on unsupported platforms so callers never show the
  /// rationale dialog outside Android.
  Future<bool> isIgnoringBatteryOptimizations() async {
    if (!Platform.isAndroid) return true;

    try {
      final bool? ignoring = await _channel.invokeMethod<bool>(
        'isIgnoringBatteryOptimizations',
      );
      return ignoring ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException catch (e) {
      AppLogger.w(
        '[BatteryOptimization] Status check failed: ${e.message}',
      );
      return true;
    }
  }

  /// Opens the system request dialog.
  ///
  /// Returns `true` when the OS UI was shown (or the app is already exempt),
  /// `false` when this device could not show it and the caller should offer
  /// the app settings screen instead.
  Future<bool> requestIgnoreBatteryOptimizations() async {
    if (!Platform.isAndroid) return true;

    try {
      final bool? opened = await _channel.invokeMethod<bool>(
        'requestIgnoreBatteryOptimizations',
      );
      return opened ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      AppLogger.w(
        '[BatteryOptimization] Request failed: ${e.message}',
      );
      return false;
    }
  }

  /// Opens the OS application-details screen (fallback path).
  Future<void> openAppSettings() async {
    if (!Platform.isAndroid) return;

    try {
      await _channel.invokeMethod<void>('openAppSettings');
    } on MissingPluginException {
      // Nothing to open.
    } on PlatformException catch (e) {
      AppLogger.w(
        '[BatteryOptimization] Opening app settings failed: ${e.message}',
      );
    }
  }
}
