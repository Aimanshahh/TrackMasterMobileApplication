import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

/// A single labelled stat column used in the vehicle status bottom sheet.
/// One value on top (bold) and a grey label below — e.g. "Moving / 00:12:33".
class VehicleStatColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool isGreen;
  final Color? textColor;

  const VehicleStatColumn({
    super.key,
    required this.label,
    required this.value,
    this.isGreen = false,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: Spacing.font(1.6),
            fontWeight: FontWeight.bold,
            color: textColor ??
                (isGreen ? AppColors.klightGreenColor : AppColors.kBlack),
          ),
        ),
        Spacing.y(0.25),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: Spacing.font(1.15),
            color: AppColors.kgrey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
