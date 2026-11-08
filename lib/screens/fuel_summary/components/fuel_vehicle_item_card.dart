import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/fuel_summary_model.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// Renders a single vehicle's fuel telemetry data with progress bars.
class FuelVehicleItemCard extends StatelessWidget {
  final FuelVehicleSummary summary;

  const FuelVehicleItemCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final fuelConsumed = summary.fuelConsumed != null
        ? '${summary.fuelConsumed!.toStringAsFixed(1)} ${'fuel_summary.liters'.tr()}'
        : 'N/A';
    final fuelAvg = summary.fuelAvg != null
        ? '${summary.fuelAvg!.toStringAsFixed(1)} ${'fuel_summary.liters'.tr()}/100${'fuel_summary.km'.tr()}'
        : 'N/A';
    final fuelStart = summary.fuelStart != null
        ? '${summary.fuelStart!.toStringAsFixed(1)} ${'fuel_summary.liters'.tr()}'
        : 'N/A';
    final fuelEnd = summary.fuelEnd != null
        ? '${summary.fuelEnd!.toStringAsFixed(1)} ${'fuel_summary.liters'.tr()}'
        : 'N/A';
    final refuels =
        summary.refuelCount != null ? summary.refuelCount.toString() : 'N/A';
    final thefts =
        summary.theftCount != null ? summary.theftCount.toString() : 'N/A';

    final double startRatio = (summary.fuelStart ?? 0.0) / 100.0;
    final double endRatio = (summary.fuelEnd ?? 0.0) / 100.0;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(3.5),
        vertical: SizeConfig.h(0.6),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(4.0),
        vertical: SizeConfig.h(1.8),
      ),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: CustomTextWidget(
                  text: summary.deviceName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kBlack,
                  ),
                ),
              ),
              Flexible(
                child: CustomTextWidget(
                  text: fuelAvg,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.korangelight,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: SizeConfig.h(0.4)),
          CustomTextWidget(
            text: 'fuel_summary.total_consumed'.tr(args: [fuelConsumed]),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.kborderGrey,
            ),
          ),
          SizedBox(height: SizeConfig.h(1.8)),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomTextWidget(
                          text: "fuel_summary.start_level".tr(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.kborderGrey,
                          ),
                        ),
                        CustomTextWidget(
                          text: fuelStart,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.kBlack,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: SizeConfig.h(0.6)),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: summary.fuelStart != null
                            ? startRatio.clamp(0.0, 1.0)
                            : 0.0,
                        minHeight: 6,
                        backgroundColor: AppColors.kbackground,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.kPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: SizeConfig.w(6.0)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomTextWidget(
                          text: "fuel_summary.end_level".tr(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.kborderGrey,
                          ),
                        ),
                        CustomTextWidget(
                          text: fuelEnd,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.kBlack,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: SizeConfig.h(0.6)),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: summary.fuelEnd != null
                            ? endRatio.clamp(0.0, 1.0)
                            : 0.0,
                        minHeight: 6,
                        backgroundColor: AppColors.kbackground,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.klightGreenColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: SizeConfig.h(2.0)),
          Wrap(
            spacing: SizeConfig.w(2.5),
            runSpacing: SizeConfig.h(0.8),
            children: [
              _StatusChip(
                icon: Icons.local_gas_station_rounded,
                label: 'fuel_summary.refuels'.tr(args: [refuels]),
                color: AppColors.klightGreenColor,
                bgColor: AppColors.klightGreenColor.withValues(alpha: 0.12),
              ),
              _StatusChip(
                icon: Icons.warning_amber_rounded,
                label: 'fuel_summary.thefts'.tr(args: [thefts]),
                color: AppColors.kRed,
                bgColor: AppColors.kRed.withValues(alpha: 0.12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(2.0),
        vertical: SizeConfig.h(0.5),
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: SizeConfig.s(3.2),
            color: color,
          ),
          SizedBox(width: SizeConfig.w(1.0)),
          CustomTextWidget(
            text: label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
