import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Loading skeleton loader for the Fuel Price widget.
class FuelLoadingSkeleton extends StatelessWidget {
  const FuelLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.all(3.5),
      height: SizeConfig.h(28.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radius(4.0),
        border: Border.all(
          color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
        ),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: SizeConfig.w(2.0),
          mainAxisSpacing: SizeConfig.h(2.0),
          childAspectRatio: 1.45,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.kGreyFillColor,
              borderRadius: Spacing.radius(3.0),
            ),
          );
        },
      ),
    );
  }
}
