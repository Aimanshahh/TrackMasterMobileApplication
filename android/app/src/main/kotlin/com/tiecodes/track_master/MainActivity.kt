package com.tiecodes.track_master

import android.annotation.SuppressLint
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the small platform bridge that lets Dart manage the Android
 * battery-optimization exemption.
 *
 * A foreground service is NOT exempt from Doze, so the app has to ask the
 * user for the exemption explicitly; there is no Dart-only way to do it and
 * adding a plugin dependency for one intent is not worth it.
 */
class MainActivity : FlutterActivity() {

    private companion object {
        const val BATTERY_CHANNEL = "com.tiecodes.track_master/battery_optimization"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isIgnoringBatteryOptimizations" ->
                        result.success(isIgnoringBatteryOptimizations())

                    "requestIgnoreBatteryOptimizations" ->
                        result.success(requestIgnoreBatteryOptimizations())

                    "openAppSettings" -> {
                        openAppSettings()
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    @SuppressLint("BatteryLife")
    private fun isIgnoringBatteryOptimizations(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val powerManager =
            getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return true
        return powerManager.isIgnoringBatteryOptimizations(packageName)
    }

    /**
     * Shows the system "ignore battery optimizations" dialog.
     *
     * Returns true when the system UI was opened (the user still has to
     * confirm), false when no activity could handle the intent.
     */
    @SuppressLint("BatteryLife")
    private fun requestIgnoreBatteryOptimizations(): Boolean {
        if (isIgnoringBatteryOptimizations()) return true
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return false

        return try {
            startActivity(
                Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:$packageName")
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
            true
        } catch (_: ActivityNotFoundException) {
            // Some OEM builds hide the per-app dialog; fall back to the
            // battery-optimization list so the user can still allow it.
            try {
                startActivity(
                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
            } catch (_: ActivityNotFoundException) {
                // Nothing else we can do; caller opens app settings instead.
            }
            false
        }
    }

    private fun openAppSettings() {
        try {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:$packageName")
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
        } catch (_: ActivityNotFoundException) {
            // Ignored: the settings screen is unavailable on this build.
        }
    }
}
