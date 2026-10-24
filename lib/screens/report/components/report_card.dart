import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/utils/size_config.dart';

class ReportCard extends StatelessWidget {
  final IconData icon; // Material IconData — simple & reliable
  final String label;
  final VoidCallback onTap;

  const ReportCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double circleSize = SizeConfig.w(18.0);

    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: SizeConfig.h(2.5),
            horizontal: SizeConfig.w(2.0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Red circle with white Material icon
              Container(
                width: circleSize,
                height: circleSize,
                decoration: const BoxDecoration(
                  color: AppColors.kPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColors.kWhite,
                  size: circleSize * 0.48,
                ),
              ),
              SizedBox(height: SizeConfig.h(1.5)),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: SizeConfig.textMultiplier * 1.65,
                  fontWeight: FontWeight.w400,
                  color: AppColors.kBlack,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
