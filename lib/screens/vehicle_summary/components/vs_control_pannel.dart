import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class VsVehicleControlPanel extends StatelessWidget {
  final DeviceModel device;

  const VsVehicleControlPanel({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.all(3.5),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: Column(
        children: [
          // ── Section header
          Row(
            children: [
              Container(
                width: 4,
                height: SizeConfig.h(2.5),
                decoration: BoxDecoration(
                  color: AppColors.kPrimary,
                  borderRadius: Spacing.radius(1.0),
                ),
              ),
              Spacing.x(2.0),
              CustomTextWidget(
                text: 'vehicle_summary.vehicle_control'.tr(),
                style: TextStyle(
                  color: AppColors.kBlack,
                  fontSize: Spacing.font(2.0),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Spacing.y(2.5),

          // ── Car image full-width
          Image.asset(
            device.vehicleIconAsset,
            width: double.infinity,
            height: SizeConfig.h(16.0),
            fit: BoxFit.contain,
          ),
          Spacing.y(2.5),

          // ── Battery indicator row
          _BatteryRow(
            percentage: device.deviceData?.batteryPercentage,
            isCharging: device.isCharging,
          ),
          Spacing.y(2.5),

          // ── Divider
          Divider(color: AppColors.kgrey.withValues(alpha: 0.15), height: 1),
          Spacing.y(2.5),

          // ── Today stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _TodayStatItem(
                label: 'vehicle_summary.today_km'.tr(),
                value: device.todayKm,
                valueColor: AppColors.kbluelight,
              ),
              _VerticalDivider(),
              _TodayStatItem(
                label: 'vehicle_summary.today_ltr'.tr(),
                value: device.todayLtr,
                valueColor: AppColors.korangelight,
              ),
              _VerticalDivider(),
              _TodayStatItem(
                label: 'vehicle_summary.today_pkr'.tr(),
                value: device.todayPkr,
                valueColor: AppColors.klightGreenColor,
              ),
            ],
          ),
          Spacing.y(2.5),

          // ── Lock button
          _LockButton(device: device),
        ],
      ),
    );
  }
}

// ── Battery row
class _BatteryRow extends StatelessWidget {
  final double? percentage;
  final bool isCharging;

  const _BatteryRow({
    this.percentage,
    required this.isCharging,
  });

  @override
  Widget build(BuildContext context) {
    final int pct = percentage?.round() ?? 0;
    final Color battColor = pct > 60
        ? AppColors.klightGreenColor
        : pct > 25
            ? AppColors.klightYellowColor
            : AppColors.kPrimary;
    return Row(
      children: [
        // Icon
        Image.asset(
          "assets/Images/battery.png",
          width: SizeConfig.w(12.0),
        ),
        Spacing.x(3.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomTextWidget(
                    text: isCharging ? 'vehicles.battery_connected'.tr() : 'vehicles.battery_disconnected'.tr(),
                    style: TextStyle(
                      color: isCharging ? AppColors.klightGreenColor : AppColors.kRed,
                      fontSize: Spacing.font(1.3),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  CustomTextWidget(
                    text: percentage != null ? '$pct%' : '—',
                    style: TextStyle(
                      color: battColor,
                      fontSize: Spacing.font(1.5),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Spacing.y(0.75),
              ClipRRect(
                borderRadius: Spacing.radius(2.0),
                child: LinearProgressIndicator(
                  value: (percentage ?? 0) / 100,
                  minHeight: SizeConfig.h(1.0),
                  backgroundColor: AppColors.kgrey.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(battColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Today stat item
class _TodayStatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _TodayStatItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomTextWidget(
          text: value,
          style: TextStyle(
            color: valueColor,
            fontSize: Spacing.font(2.0),
            fontWeight: FontWeight.w800,
          ),
        ),
        Spacing.y(0.4),
        CustomTextWidget(
          text: label,
          style: TextStyle(
            color: AppColors.kgrey,
            fontSize: Spacing.font(1.2),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ── Thin vertical divider
class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: SizeConfig.h(4.5),
      color: AppColors.kgrey.withValues(alpha: 0.2),
    );
  }
}

// ── Lock / unlock button
class _LockButton extends StatelessWidget {
  final DeviceModel device;

  const _LockButton({required this.device});

  @override
  Widget build(BuildContext context) {
    final bool isLocked = device.isLocked;
    final bool isSending = context.watch<LocationProvider>().isSendingCommand;

    return ZoomTapWidget(
      onTap: isSending
          ? () {}
          : () => context
              .read<LocationProvider>()
              .toggleDeviceLockState(context, device),
      child: Container(
        width: double.infinity,
        padding: Spacing.v(2.0),
        decoration: BoxDecoration(
          color: isLocked ? AppColors.kRed : AppColors.klightGreenColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSending)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: AppColors.kWhite,
                  strokeWidth: 2,
                ),
              )
            else ...[
              Icon(
                isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                color: AppColors.kWhite,
                size: 20,
              ),
              Spacing.x(2.0),
              CustomTextWidget(
                text: isLocked
                    ? 'vehicles.engine_locked_tap'.tr()
                    : 'vehicles.engine_active_tap'.tr(),
                style: TextStyle(
                  color: AppColors.kWhite,
                  fontSize: Spacing.font(1.6),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
