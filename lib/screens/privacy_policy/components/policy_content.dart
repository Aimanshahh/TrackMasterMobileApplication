import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class PolicyContent extends StatelessWidget {
  const PolicyContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(3.5),
        vertical: SizeConfig.h(0.6),
      ),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(4.0),
          vertical: SizeConfig.h(2.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextWidget(
              text: "privacy_policy_screen.h1".tr(),
              type: TextType.body1,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.kBlack),
            ),
            SizedBox(height: SizeConfig.h(1.0)),
            CustomTextWidget(
              text: "privacy_policy_screen.b1".tr(),
              type: TextType.body2,
              style: const TextStyle(color: AppColors.kSubtitleColor, height: 1.4),
            ),
            SizedBox(height: SizeConfig.h(2.0)),
            CustomTextWidget(
              text: "privacy_policy_screen.h2".tr(),
              type: TextType.body1,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.kBlack),
            ),
            SizedBox(height: SizeConfig.h(1.0)),
            CustomTextWidget(
              text: "privacy_policy_screen.b2".tr(),
              type: TextType.body2,
              style: const TextStyle(color: AppColors.kSubtitleColor, height: 1.4),
            ),
            SizedBox(height: SizeConfig.h(2.0)),
            CustomTextWidget(
              text: "privacy_policy_screen.h3".tr(),
              type: TextType.body1,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.kBlack),
            ),
            SizedBox(height: SizeConfig.h(1.0)),
            CustomTextWidget(
              text: "privacy_policy_screen.b3".tr(),
              type: TextType.body2,
              style: const TextStyle(color: AppColors.kSubtitleColor, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
