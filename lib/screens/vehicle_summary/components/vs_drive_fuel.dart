import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class VsDriveFuelRow extends StatelessWidget {
  final DeviceModel device;

  const VsDriveFuelRow({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final double km =
        device.deviceData?.mileage ?? double.tryParse(device.todayKm) ?? 0.0;
    final double ltr = (device.fuelQuantity != null && device.fuelQuantity! > 0.0)
        ? device.fuelQuantity!
        : (double.tryParse(device.todayLtr) ?? 0.0);

    return Row(
      children: [
        Expanded(
          child: _MetricPill(
            icon: 'assets/icons/vehicle/drive.png',
            label: 'vehicle_summary.drive'.tr(),
            value: '${km.toStringAsFixed(1)} KM',
            iconColor: AppColors.kbluelight,
          ),
        ),
        Spacing.x(3.0),
        Expanded(
          child: _MetricPill(
            icon: 'assets/icons/vehicle/fuel.png',
            label: 'vehicle_summary.fuel'.tr(),
            value: '${ltr.toStringAsFixed(1)} Ltr',
            iconColor: AppColors.korangelight,
          ),
        ),
      ],
    );
  }
}

class _MetricPill extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color iconColor;

  const _MetricPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.all(3.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              icon,
              width: SizeConfig.w(4.5),
              height: SizeConfig.w(4.5),
              color: iconColor,
            ),
          ),
          Spacing.x(2.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomTextWidget(
                  text: label,
                  style: TextStyle(
                    color: AppColors.kgrey,
                    fontSize: Spacing.font(1.2),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CustomTextWidget(
                    text: value,
                    style: TextStyle(
                      color: AppColors.kBlack,
                      fontSize: Spacing.font(1.6),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
