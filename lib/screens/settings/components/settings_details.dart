import 'package:flutter/material.dart';
import 'package:track_master/widgets/button/custom_switch_button.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class SettingsDetails extends StatelessWidget {
  final String heading;
  final String desc;
  final String mins;
  final String icon;
  const SettingsDetails({
    super.key,
    required this.heading,
    required this.desc,
    required this.mins,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            icon,
            height: SizeConfig.h(2.875),
            width: SizeConfig.w(8.0),
            color: AppColors.kPrimary,
          ),
          Spacing.x(1.25),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextWidget(
                  text: heading,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
              CustomTextWidget(
                  text: desc,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Spacing.y(0.625),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Spacing.x(2.5),
                    Container(
                      padding: Spacing.h(3.75),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: AppColors.dropdownBg),
                      child: const CustomTextWidget(text: "Minutes"),
                    ),
                    Spacing.x(2.5),
                    Container(
                      padding: Spacing.hv(2.5, 0.625),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: AppColors.dropdownBg),
                      child: CustomTextWidget(
                        text: mins,
                        style: const TextStyle(fontSize: 13),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
          const CustomSwitchButton()
        ],
      ),
    );
  }
}
