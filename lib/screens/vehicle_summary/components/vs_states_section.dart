import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/models/devices/device_summary_data.dart';

class VsStatsSection extends StatelessWidget {
  final DeviceModel device;
  final DeviceSummaryData? summary;
  final bool isLoading;

  const VsStatsSection({
    super.key,
    required this.device,
    this.summary,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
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
              text: 'vehicle_summary.last_7_days'.tr(),
              style: TextStyle(
                color: AppColors.kBlack,
                fontSize: Spacing.font(2.0),
                fontWeight: FontWeight.w700,
              ),
            ),
            if (isLoading) ...[
              Spacing.x(2.0),
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.kPrimary),
                ),
              ),
            ],
          ],
        ),
        Spacing.y(2.0),

        // Row 1: coloured status cards with left thin stripe
        Row(
          children: [
            Expanded(
              child: _ColorStatCard(
                icon: 'assets/icons/vehicle/parked.png',
                label: 'vehicle_summary.parked'.tr(),
                value: summary != null ? summary!.parkedDuration : device.parkedDuration,
                iconColor: AppColors.kPrimary,
              ),
            ),
            Spacing.x(2.0),
            Expanded(
              child: _ColorStatCard(
                icon: 'assets/icons/vehicle/carr.png',
                label: 'vehicle_summary.idle'.tr(),
                value: summary != null ? summary!.idleDuration : device.idleDuration,
                iconColor: AppColors.korangelight,
              ),
            ),
            Spacing.x(2.0),
            Expanded(
              child: _ColorStatCard(
                icon: 'assets/icons/vehicle/drive.png',
                label: 'vehicle_summary.drive'.tr(),
                value: summary != null ? summary!.driveDuration : device.driveDuration,
                iconColor: AppColors.klightGreenColor,
              ),
            ),
          ],
        ),
        Spacing.y(2.0),

        // Row 2: white metric cards with left thin stripe (2-column)
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: SizeConfig.w(3.0),
          mainAxisSpacing: SizeConfig.h(1.5),
          childAspectRatio: 1.6,
          children: [
            _WhiteStatCard(
              icon: 'assets/icons/vehicle/max.png',
              label: 'vehicle_summary.max_speed'.tr(),
              value: summary != null ? summary!.maxSpeed : device.maxSpeedDisplay,
              iconColor: AppColors.korangelight,
            ),
            _WhiteStatCard(
              icon: 'assets/icons/vehicle/avg.png',
              label: 'vehicle_summary.avg_speed'.tr(),
              value: summary != null ? summary!.avgSpeed : device.averageSpeedDisplay,
              iconColor: AppColors.kbluelight,
            ),
            _WhiteStatCard(
              icon: 'assets/icons/vehicle/fuel.png',
              label: 'vehicle_summary.fuel_used'.tr(),
              value: summary != null ? summary!.fuelUsed : device.fuelConsumptionDisplay,
              iconColor: AppColors.referEmailBlue,
            ),
            _WhiteStatCard(
              icon: 'assets/icons/vehicle/overspeed.png',
              label: 'vehicle_summary.overspeed'.tr(),
              value: summary != null ? summary!.overspeed : device.overspeedDisplay,
              iconColor: AppColors.kPrimary,
            ),
          ],
        ),
        Spacing.y(2.0),

        // Row 3: Trips + Distance + Stop Count with left thin stripe
        Row(
          children: [
            Expanded(
              child: _AccentStatCard(
                icon: 'assets/icons/vehicle/trip.png',
                label: 'vehicle_summary.trips'.tr(),
                value: summary != null ? summary!.trips : device.tripsDisplay,
                accent: AppColors.referEmailBlue,
              ),
            ),
            Spacing.x(2.0),
            Expanded(
              child: _AccentStatCard(
                icon: 'assets/icons/vehicle/distance.png',
                label: 'vehicle_summary.distance'.tr(),
                value: summary != null ? summary!.distance : device.distanceTravelledDisplay,
                accent: const Color(0xFF2563EB),
              ),
            ),
            Spacing.x(2.0),
            Expanded(
              child: _AccentStatCard(
                icon: 'assets/icons/logos/stop.png',
                label: 'playback.stops'.tr(),
                value: summary != null ? summary!.stopCount : device.stopCountDisplay,
                accent: AppColors.korangelight,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Coloured status card (Parked / Idle / Drive)
class _ColorStatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color iconColor;

  const _ColorStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3,
              child: Container(color: iconColor),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: SizeConfig.w(3.0),
                top: SizeConfig.h(1.2),
                bottom: SizeConfig.h(1.2),
                right: SizeConfig.w(1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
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
                  Spacing.y(1.5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: CustomTextWidget(
                      text: value,
                      style: TextStyle(
                        color: AppColors.kBlack,
                        fontSize: Spacing.font(1.5),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Spacing.y(0.25),
                  CustomTextWidget(
                    text: label,
                    style: TextStyle(
                      color: AppColors.kgrey,
                      fontSize: Spacing.font(1.2),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── White metric card (Speed / Fuel / Overspeed)
class _WhiteStatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color iconColor;

  const _WhiteStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3,
              child: Container(color: iconColor),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: SizeConfig.w(3.0),
                top: SizeConfig.h(1.0),
                bottom: SizeConfig.h(1.0),
                right: SizeConfig.w(1.5),
              ),
              child: Row(
                children: [
                  Container(
                    padding: Spacing.all(1.5),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      icon,
                      width: SizeConfig.w(5.0),
                      height: SizeConfig.w(5.0),
                      color: iconColor,
                    ),
                  ),
                  Spacing.x(2.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: CustomTextWidget(
                            text: value,
                            style: TextStyle(
                              color: AppColors.kBlack,
                              fontSize: Spacing.font(1.5),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        CustomTextWidget(
                          text: label,
                          style: TextStyle(
                            color: AppColors.kgrey,
                            fontSize: Spacing.font(1.2),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Accent tall card (Trips / Distance / Stop Count)
class _AccentStatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color accent;

  const _AccentStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(3.0),
        vertical: SizeConfig.h(1.2),
      ),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: Spacing.all(1.5),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              icon,
              width: SizeConfig.w(5.0),
              height: SizeConfig.w(5.0),
              color: accent,
            ),
          ),
          Spacing.y(1.5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CustomTextWidget(
              text: value,
              style: TextStyle(
                color: AppColors.kBlack,
                fontSize: Spacing.font(1.8),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          CustomTextWidget(
            text: label,
            style: TextStyle(
              color: AppColors.kgrey,
              fontSize: Spacing.font(1.2),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
