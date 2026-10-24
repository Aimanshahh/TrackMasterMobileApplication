import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class CircleIconButton extends StatelessWidget {
  final dynamic icon;
  final Color color;
  final bool isHugeIcon;
  final VoidCallback onTap;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isHugeIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        height: SizeConfig.s(9.5),
        width: SizeConfig.s(9.5),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: isHugeIcon
              ? HugeIcon(
                  icon: icon,
                  color: AppColors.kWhite,
                  size: Spacing.font(1.8),
                )
              : Icon(
                  icon,
                  color: AppColors.kWhite,
                  size: Spacing.font(1.8),
                ),
        ),
      ),
    );
  }
}
