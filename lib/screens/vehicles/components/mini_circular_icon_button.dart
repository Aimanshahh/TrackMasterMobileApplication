import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';

class MiniCircularIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const MiniCircularIconButton({
    super.key,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap ?? () {},
      child: Container(
        height: SizeConfig.s(6.25),
        width: SizeConfig.s(6.25),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
        child: Icon(
          icon,
          color: AppColors.kWhite,
          size: 18,
        ),
      ),
    );
  }
}
