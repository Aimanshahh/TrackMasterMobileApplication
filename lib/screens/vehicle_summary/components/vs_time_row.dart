import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class VsTimeRow extends StatelessWidget {
  final DeviceModel device;

  const VsTimeRow({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TimeCard(
            label: 'playback.start_time'.tr(),
            time: device.formattedEngineOnTime,
            address: device.displayAddress,
            iconColor: AppColors.klightGreenColor,
          ),
        ),
        Spacing.x(3.0),
        Expanded(
          child: _TimeCard(
            label: 'playback.end_time'.tr(),
            time: device.formattedEngineOffTime,
            address: device.displayAddress,
            iconColor: AppColors.kPrimary,
          ),
        ),
      ],
    );
  }
}

class _TimeCard extends StatelessWidget {
  final String label;
  final String time;
  final String address;
  final Color iconColor;

  const _TimeCard({
    required this.label,
    required this.time,
    required this.address,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.access_time_rounded,
                  color: iconColor,
                  size: SizeConfig.w(4.0),
                ),
              ),
              Spacing.x(1.5),
              CustomTextWidget(
                text: label,
                style: TextStyle(
                  color: AppColors.kgrey,
                  fontSize: Spacing.font(1.3),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Spacing.y(1.5),
          CustomTextWidget(
            text: time.isNotEmpty ? time : "--:--",
            style: TextStyle(
              color: AppColors.kBlack,
              fontSize: Spacing.font(1.8),
              fontWeight: FontWeight.w700,
            ),
          ),
          Spacing.y(1.0),
          Row(
            children: [
              Image.asset(
                'assets/icons/logos/pin.png',
                width: SizeConfig.w(3.5),
                height: SizeConfig.w(3.5),
                color: AppColors.kgrey,
              ),
              Spacing.x(1.0),
              Expanded(
                child: CustomTextWidget(
                  text: address,
                  maxLines: 1,
                  style: TextStyle(
                    color: AppColors.kgrey,
                    fontSize: Spacing.font(1.1),
                    fontWeight: FontWeight.w400,
                    overflow: TextOverflow.ellipsis,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
