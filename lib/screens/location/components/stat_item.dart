import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

class StatItem extends StatelessWidget {
  final String value;
  final String label;

  const StatItem({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: Spacing.font(1.6),
            fontWeight: FontWeight.bold,
            color: AppColors.kBlack,
          ),
        ),
        Spacing.y(0.25),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: Spacing.font(1.1),
            color: AppColors.kgrey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
