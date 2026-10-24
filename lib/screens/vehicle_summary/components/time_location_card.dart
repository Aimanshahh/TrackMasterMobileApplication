import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class TimeLocationCard extends StatelessWidget {
  final String title;
  final String time;
  const TimeLocationCard({
    super.key, 
    required this.title, 
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextWidget(
            text: title,
            style: TextStyle(
              color: AppColors.kWhite, 
              fontSize: Spacing.font(1.5),
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              CustomTextWidget(
                text: time,
                style: TextStyle(
                  color: AppColors.kWhite,
                  fontSize: Spacing.font(1.5),
                  fontWeight: FontWeight.normal,
                ),
              ),
              Spacing.x(1.25),
              const Icon(Icons.arrow_drop_down_sharp, color: AppColors.kWhite),
            ],
          ),
          Row(
            children: [
              Image.asset(
                "assets/icons/logos/pin.png",
                height: SizeConfig.h(1.5),
                width: SizeConfig.w(3.75),
              ),
              Spacing.x(1.25),
              Flexible(
                child: CustomTextWidget(
                  text: "Sargodha GPO, Punjab, 40311.",
                  style: TextStyle(
                    color: AppColors.kWhite,
                    fontSize: Spacing.font(1.25),
                    fontWeight: FontWeight.normal,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
