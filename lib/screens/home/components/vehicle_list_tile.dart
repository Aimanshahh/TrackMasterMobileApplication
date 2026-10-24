import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/utils/time_ago_helper.dart';

/// A single vehicle row tile used in the Live Vehicles section on the Home screen.
///
/// Displays:
///  - Vehicle name + plate number
///  - Colored status badge (Running / Idle / Parked / No Signal)
///  - Speed (km/h)
///  - Last seen / address
///  - Battery level indicator with connect/disconnect status
///
/// Rules:
///  - Pure display widget — no logic, no setState, no controllers
///  - One class per file
///  - ZoomTapWidget for tap interaction
class VehicleListTile extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback? onTap;

  const VehicleListTile({
    super.key,
    required this.device,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final VehicleStatus status = device.status;
    final double speed = device.deviceData?.speed ?? 0.0;
    final double? battery = device.deviceData?.batteryPercentage;
    final bool isBatteryConnected = device.isCharging;
    final String address = _resolveAddress();
    final Color statusColor = _statusColor(status);
    final String statusLabel = _statusLabel(status);
    final IconData statusIcon = _statusIcon(status);

    // Battery icon circle color: green = connected, red = disconnected
    final Color circleIconColor = status == VehicleStatus.noData
        ? (isBatteryConnected ? AppColors.klightGreenColor : AppColors.kRed)
        : statusColor;

    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        margin: Spacing.only(bottom: 2.5),
        padding: Spacing.hv(4.0, 2.8),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: Spacing.radius(4.0),
          boxShadow: [
            BoxShadow(
              color: AppColors.kBlack.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Status icon circle ──────────────────────────────────────
            Container(
              width: SizeConfig.w(11.0),
              height: SizeConfig.w(11.0),
              decoration: BoxDecoration(
                color: circleIconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                statusIcon,
                color: circleIconColor,
                size: Spacing.icon(5.5),
              ),
            ),
            Spacing.x(3.0),

            // ── Vehicle info ────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + status badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          device.name,
                          style: TextStyle(
                            color: AppColors.kBlack,
                            fontSize: Spacing.font(1.85),
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Spacing.x(2.0),
                      _StatusBadge(label: statusLabel, color: statusColor),
                    ],
                  ),

                  Spacing.y(0.6),

                  // Plate + speed
                  Row(
                    children: [
                      if (device.plateNumber != null &&
                          device.plateNumber!.isNotEmpty) ...[
                        Icon(
                          Icons.credit_card_rounded,
                          size: Spacing.icon(3.0),
                          color: AppColors.kgrey,
                        ),
                        Spacing.x(1.0),
                        Text(
                          device.plateNumber!,
                          style: TextStyle(
                            color: AppColors.kSubtitleColor,
                            fontSize: Spacing.font(1.5),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Spacing.x(3.0),
                      ],
                      Icon(
                        Icons.speed_rounded,
                        size: Spacing.icon(3.0),
                        color: AppColors.kgrey,
                      ),
                      Spacing.x(1.0),
                      Text(
                        '${speed.toStringAsFixed(0)} km/h',
                        style: TextStyle(
                          color: AppColors.kSubtitleColor,
                          fontSize: Spacing.font(1.5),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  Spacing.y(0.6),

                                  // ── Battery percentage + connect/disconnect ──────────────
                  _BatteryStatusRow(
                    percentage: battery,
                    isConnected: isBatteryConnected,
                  ),

                  Spacing.y(0.6),

                  // ── Expiry / Validation date ──
                  Row(
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: Spacing.icon(3.0),
                        color: (device.remainingDays != null && device.remainingDays! <= 10)
                            ? AppColors.kRed
                            : (device.remainingDays != null && device.remainingDays! <= 30)
                                ? AppColors.korangelight
                                : AppColors.klightGreenColor,
                      ),
                      Spacing.x(1.0),
                      Text(
                        'vehicles.expiry_date'.tr(args: [device.formattedExpirationDate]),
                        style: TextStyle(
                          color: (device.remainingDays != null && device.remainingDays! <= 10)
                              ? AppColors.kRed
                              : (device.remainingDays != null && device.remainingDays! <= 30)
                                  ? AppColors.korangelight
                                  : AppColors.kSubtitleColor,
                          fontSize: Spacing.font(1.45),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  Spacing.y(0.6),

                  // Address / last seen
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: Spacing.icon(3.0),
                        color: AppColors.kgrey,
                      ),
                      Spacing.x(1.0),
                      Expanded(
                        child: Text(
                          address,
                          style: TextStyle(
                            color: AppColors.kSubtitleColor,
                            fontSize: Spacing.font(1.45),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Chevron ─────────────────────────────────────────────────
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.kgrey,
                size: Spacing.icon(5.0),
              ),
          ],
        ),
      ),
    );
  }

  String _resolveAddress() {
    final addr = device.deviceData?.address;
    if (addr != null && addr.isNotEmpty && addr != '-') return addr;
    final deviceTime = device.deviceData?.deviceTime;
    if (deviceTime != null && deviceTime.isNotEmpty) {
      return TimeAgoHelper.format(deviceTime);
    }
    return 'vehicles.no_location_data'.tr();
  }

  static Color _statusColor(VehicleStatus s) {
    switch (s) {
      case VehicleStatus.running:
        return AppColors.klightGreenColor;
      case VehicleStatus.idle:
        return AppColors.korangelight;
      case VehicleStatus.stopped:
        return AppColors.kParkedColor;
      case VehicleStatus.noData:
        return AppColors.kgrey;
    }
  }

  static String _statusLabel(VehicleStatus s) {
    switch (s) {
      case VehicleStatus.running:
        return 'vehicles.running'.tr();
      case VehicleStatus.idle:
        return 'vehicles.idle'.tr();
      case VehicleStatus.stopped:
        return 'vehicles.parked'.tr();
      case VehicleStatus.noData:
        return 'vehicles.no_signal'.tr();
    }
  }

  static IconData _statusIcon(VehicleStatus s) {
    switch (s) {
      case VehicleStatus.running:
        return Icons.directions_car_rounded;
      case VehicleStatus.idle:
        return Icons.pause_circle_rounded;
      case VehicleStatus.stopped:
        return Icons.local_parking_rounded;
      case VehicleStatus.noData:
        return Icons.battery_alert_rounded;
    }
  }
}

// ─── Status badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.hv(2.0, 0.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: Spacing.radius(3.0),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: Spacing.font(1.35),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Battery status row (connect/disconnect + bar) ────────────────────────────

class _BatteryStatusRow extends StatelessWidget {
  final double? percentage;
  final bool isConnected;

  const _BatteryStatusRow({
    required this.percentage,
    required this.isConnected,
  });

  Color get _barColor {
    if (!isConnected) return AppColors.kRed;
    final pct = (percentage ?? 0).clamp(0.0, 100.0);
    if (pct >= 60) return AppColors.klightGreenColor;
    if (pct >= 30) return AppColors.korangelight;
    return AppColors.kRed;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ── Battery connect/disconnect chip ──
        Container(
          padding: Spacing.hv(1.5, 0.4),
          decoration: BoxDecoration(
            color: isConnected
                ? AppColors.klightGreenColor.withValues(alpha: 0.12)
                : AppColors.kRed.withValues(alpha: 0.10),
            borderRadius: Spacing.radius(2.0),
            border: Border.all(
              color: isConnected
                  ? AppColors.klightGreenColor.withValues(alpha: 0.35)
                  : AppColors.kRed.withValues(alpha: 0.30),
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
                size: Spacing.icon(2.8),
                color:
                    isConnected ? AppColors.klightGreenColor : AppColors.kRed,
              ),
              Spacing.x(0.8),
              Text(
                isConnected ? 'vehicles.connected'.tr() : 'vehicles.disconnected'.tr(),
                style: TextStyle(
                  fontSize: Spacing.font(1.1),
                  fontWeight: FontWeight.w700,
                  color:
                      isConnected ? AppColors.klightGreenColor : AppColors.kRed,
                ),
              ),
            ],
          ),
        ),

        // ── Battery bar (shown if percentage is available) ──
        if (percentage != null) ...[
          Spacing.x(2.0),
          Expanded(
            child: ClipRRect(
              borderRadius: Spacing.radius(1.5),
              child: LinearProgressIndicator(
                value: (percentage! / 100.0).clamp(0.0, 1.0),
                minHeight: SizeConfig.h(0.7),
                backgroundColor: AppColors.kLighterGreyBorderColor,
                valueColor: AlwaysStoppedAnimation<Color>(_barColor),
              ),
            ),
          ),
          Spacing.x(1.5),
          Text(
            '${percentage!.toStringAsFixed(0)}%',
            style: TextStyle(
              color: _barColor,
              fontSize: Spacing.font(1.3),
              fontWeight: FontWeight.w600,
            ),
          ),
        ] else ...[
          Spacing.x(2.0),
          Text(
            'vehicles.no_battery_data'.tr(),
            style: TextStyle(
              fontSize: Spacing.font(1.2),
              color: AppColors.kgrey,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}
