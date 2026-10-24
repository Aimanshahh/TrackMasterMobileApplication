import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class TodayInfoWidget extends StatelessWidget {
  final String value;
  final String title;

  const TodayInfoWidget({
    super.key,
    required this.value,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.v(0.6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                "assets/icons/vehicle/vectorWhte.png",
                height: SizeConfig.h(4.2),
                color: AppColors.kgrey,
              ),
              Spacing.x(3.5),
              Positioned(
                bottom: 0,
                child: Image.asset(
                  "assets/icons/vehicle/vectorRed.png",
                  height: SizeConfig.h(2.2),
                ),
              ),
            ],
          ),
          Spacing.x(2.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.kBlack.withValues(alpha: 0.80),
                  fontWeight: FontWeight.w500,
                  fontSize: Spacing.font(1.4),
                ),
              ),
              CustomTextWidget(
                text: value,
                style: TextStyle(
                  color: AppColors.kPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: Spacing.font(1.5),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
