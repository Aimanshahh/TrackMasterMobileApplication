import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

/// Displays a colored pill indicating battery connection state.
/// Green = connected & high, orange = connected & medium, red = disconnected
/// or critically low.
class BatteryConnectStatus extends StatelessWidget {
  final double? batteryPercentage;
  final bool isConnected;

  const BatteryConnectStatus({
    super.key,
    required this.batteryPercentage,
    required this.isConnected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: Spacing.hv(3.0, 0.8),
          decoration: BoxDecoration(
            color: (isConnected
                    ? AppColors.klightGreenColor
                    : AppColors.kRed)
                .withValues(alpha: 0.08),
            borderRadius: Spacing.radius(2.0),
            border: Border.all(
              color: (isConnected
                      ? AppColors.klightGreenColor
                      : AppColors.kRed)
                  .withValues(alpha: 0.2),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isConnected
                    ? Icons.battery_charging_full_rounded
                    : Icons.battery_alert_rounded,
                color: isConnected
                    ? AppColors.klightGreenColor
                    : AppColors.kRed,
                size: Spacing.icon(4.0),
              ),
              Spacing.x(1.5),
              Text(
                isConnected ? 'Battery: Connected' : 'Battery: Disconnected',
                style: TextStyle(
                  fontSize: Spacing.font(1.3),
                  fontWeight: FontWeight.bold,
                  color: isConnected
                      ? AppColors.klightGreenColor
                      : AppColors.kRed,
                ),
              ),
            ],
          ),
        ),
        if (batteryPercentage != null) ...[
          Spacing.x(2.0),
          Container(
            padding: Spacing.hv(3.0, 0.8),
            decoration: BoxDecoration(
              color: AppColors.korangelight.withValues(alpha: 0.08),
              borderRadius: Spacing.radius(2.0),
              border: Border.all(
                color: AppColors.korangelight.withValues(alpha: 0.2),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.battery_std_rounded,
                  color: AppColors.korangelight,
                  size: Spacing.icon(4.0),
                ),
                Spacing.x(1.5),
                Text(
                  'Battery: ${batteryPercentage!.round()}%',
                  style: TextStyle(
                    fontSize: Spacing.font(1.3),
                    fontWeight: FontWeight.bold,
                    color: AppColors.korangelight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
