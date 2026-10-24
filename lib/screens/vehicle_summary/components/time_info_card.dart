import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class TimeInfoCard extends StatelessWidget {
  const TimeInfoCard({
    super.key,
    required this.sized,
    required this.title,
    required this.subtitle,
    required this.address,
  });

  final Size sized;
  final String title;
  final String subtitle;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.only(left: 2.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextWidget(
                text: title,
                style: TextStyle(
                  color: AppColors.kWhite.withValues(alpha: 0.80),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  CustomTextWidget(
                    text: subtitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: AppColors.kWhite,
                    ),
                  ),
                  Spacing.x(2.5),
                  Image.asset(
                    "assets/icons/vehicle/drop_down.png",
                    color: AppColors.kWhite,
                    height: SizeConfig.h(1.7),
                    width: SizeConfig.w(2.5),
                  )
                ],
              ),
            ],
          ),
          Spacing.y(1.25),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset(
                "assets/icons/logos/pin.png",
                height: SizeConfig.h(2.0),
                width: SizeConfig.w(5.0),
              ),
              Spacing.x(1.25),
              FittedBox(
                child: CustomTextWidget(
                  text: address,
                  textScaleFactor: SizeConfig.w(0.13),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.kWhite,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
