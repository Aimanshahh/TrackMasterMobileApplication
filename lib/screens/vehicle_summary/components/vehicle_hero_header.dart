import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class VsHeroHeader extends StatelessWidget {
  final DeviceModel device;

  const VsHeroHeader({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(3.5),
        vertical: SizeConfig.h(0.6),
      ),
      child: Container(
        width: double.infinity,
        padding: Spacing.all(3.0),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
        ),
        child: Row(
          children: [
            // Pin icon
            Container(
              padding: Spacing.all(1.5),
              decoration: BoxDecoration(
                color: AppColors.kPrimary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/icons/logos/pin.png',
                width: SizeConfig.w(5.0),
                height: SizeConfig.w(5.0),
                color: AppColors.kPrimary,
              ),
            ),
            Spacing.x(2.5),
            // Address
            Expanded(
              child: CustomTextWidget(
                text: device.displayAddress,
                maxLines: 2,
                style: TextStyle(
                  color: AppColors.kBlack,
                  fontSize: Spacing.font(1.5),
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  height: 1.4,
                ),
              ),
            ),
            Spacing.x(2.0),
            // Date chip
            Container(
              padding: Spacing.hv(2.0, 1.0),
              decoration: BoxDecoration(
                color: AppColors.kbackgroundColor.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomTextWidget(
                text: device.formattedDate,
                style: TextStyle(
                  color: AppColors.kBlack.withValues(alpha: 0.8),
                  fontSize: Spacing.font(1.3),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
