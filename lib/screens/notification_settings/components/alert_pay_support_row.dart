import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class AlertPaySupportRow extends StatelessWidget {
  const AlertPaySupportRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(6.0),
        vertical: SizeConfig.h(2.0),
      ),
      child: Row(
        children: [
          Expanded(
            child: ZoomTapWidget(
              onTap: () {},
              child: Container(
                height: SizeConfig.h(6.0),
                decoration: BoxDecoration(
                  color: AppColors.klightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    "Pay Now",
                    style: TextStyle(
                      fontSize: Spacing.font(1.7),
                      fontWeight: FontWeight.w600,
                      color: AppColors.kSubtitleColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Spacing.x(4.0),
          Expanded(
            child: ZoomTapWidget(
              onTap: () {},
              child: Container(
                height: SizeConfig.h(6.0),
                decoration: BoxDecoration(
                  color: AppColors.klightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    "Support",
                    style: TextStyle(
                      fontSize: Spacing.font(1.7),
                      fontWeight: FontWeight.w600,
                      color: AppColors.kSubtitleColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
