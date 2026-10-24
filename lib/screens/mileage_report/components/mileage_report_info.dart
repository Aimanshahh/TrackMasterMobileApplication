import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

class MileageReportInfo extends StatelessWidget {
  const MileageReportInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          "7 days report",
          style: TextStyle(
            color: AppColors.kdimblueColor,
            fontSize: Spacing.font(2.2),
            fontWeight: FontWeight.bold,
          ),
        ),
        Spacing.y(1.2),
        Text(
          "Total Mileage: 300 km",
          style: TextStyle(
            color: AppColors.kBlack,
            fontSize: Spacing.font(1.6),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
