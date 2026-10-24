import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class ChatGridCard extends StatelessWidget {
  final dynamic icon;
  final String title;
  final Color iconColor;
  final VoidCallback onTap;

  const ChatGridCard({
    super.key,
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon is String
                ? Image.asset(
                    icon as String,
                    height: SizeConfig.h(7.5),
                    width: SizeConfig.w(15.0),
                  )
                : Container(
                    padding: Spacing.all(3.0),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon as IconData,
                      color: iconColor,
                      size: Spacing.font(4.5),
                    ),
                  ),
            Spacing.y(2.0),
            Text(
              title,
              style: TextStyle(
                color: AppColors.kBlack,
                fontSize: Spacing.font(1.6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
