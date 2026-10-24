import 'dart:ui';

import 'package:alert_banner/types/enums.dart';
import 'package:alert_banner/widgets/alert.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

/// Shows a top-of-screen glassmorphism snackbar.
///
/// [isError] true → red error icon, false → green success icon.
///
/// Usage:
/// ```dart
/// AppSnackbar.error(context, 'Email is required');
/// AppSnackbar.success(context, 'Registered successfully!');
/// AppSnackbar.show(context, isError: true, text: '...');
/// ```
class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context, {
    required bool isError,
    required String text,
    IconData? icon,
    Color? iconColor,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final double maxWidth = MediaQuery.of(context).size.width * 0.9;

    showAlertBanner(
      context,
      () {},
      Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                width: maxWidth,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.75),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                child: Row(
                  children: [
                    Icon(
                      icon ??
                          (isError
                              ? FluentIcons.error_circle_24_filled
                              : FluentIcons.checkmark_circle_24_filled),
                      color: iconColor ??
                          (isError ? Colors.redAccent : Colors.greenAccent),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontFamily: 'Mulish',
                        ),
                      ),
                    ),
                    if (actionLabel != null)
                      GestureDetector(
                        onTap: onAction,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Text(
                            actionLabel,
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Mulish',
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      alertBannerLocation: AlertBannerLocation.top,
    );
  }

  /// Convenience: red error snackbar.
  static void error(BuildContext context, String text) =>
      show(context, isError: true, text: text);

  /// Convenience: green success snackbar.
  static void success(BuildContext context, String text) =>
      show(context, isError: false, text: text);

  /// Convenience: blue info snackbar.
  static void info(BuildContext context, String text) => show(
        context,
        isError: false,
        text: text,
        icon: FluentIcons.info_24_filled,
        iconColor: Colors.blueAccent,
      );
}
