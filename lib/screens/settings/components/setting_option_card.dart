import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class SettingOptionCard extends StatelessWidget {
  final dynamic icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const SettingOptionCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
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
            horizontal: SizeConfig.w(3.0),
            vertical: SizeConfig.h(1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: SizeConfig.s(10.0),
                width: SizeConfig.s(10.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.kPrimary.withValues(alpha: 0.08),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: icon,
                    color: AppColors.kPrimary,
                    size: SizeConfig.s(5.0),
                  ),
                ),
              ),
              SizedBox(width: SizeConfig.w(3.5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextWidget(
                      text: title,
                      type: TextType.body1,
                      style: TextStyle(
                        fontSize: SizeConfig.textMultiplier * 1.8,
                        fontWeight: FontWeight.w500,
                        color: AppColors.kBlack,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: SizeConfig.h(0.4)),
                      CustomTextWidget(
                        text: subtitle!,
                        type: TextType.body2,
                        style: TextStyle(
                          fontSize: SizeConfig.textMultiplier * 1.4,
                          fontWeight: FontWeight.w400,
                          color: AppColors.kborderGrey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              HugeIcon(
                icon: HugeIcons.strokeRoundedArrowRight01,
                color: AppColors.kborderGrey,
                size: SizeConfig.s(4.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
