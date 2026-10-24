import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class BatteryIndicator extends StatelessWidget {
  const BatteryIndicator({
    super.key,
    required this.sized,
    this.percentage,
  });

  final Size sized;
  final double? percentage;

  @override
  Widget build(BuildContext context) {
    final String percentageText = percentage != null 
        ? "${percentage!.round()}%" 
        : "-";

    return Container(
      margin: Spacing.only(left: 1.25),
      alignment: Alignment.centerLeft,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            "assets/Images/battery.png",
            width: SizeConfig.w(22.0),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomTextWidget(
                text: percentageText,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.kBlack,
                ),
              ),
              CustomTextWidget(
                text: "Battery",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  color: AppColors.kBlack,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
