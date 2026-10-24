import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// A circular icon button with a label beneath, used in the action buttons row
/// of the vehicle status bottom sheet (Play Back / Icon / Lock / Share).
class VehicleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const VehicleActionButton({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ZoomTapWidget(
          onTap: onTap,
          child: Container(
            height: SizeConfig.s(12.0),
            width: SizeConfig.s(12.0),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.25),
                  blurRadius: 6,
                  spreadRadius: 1,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon,
                color: AppColors.kWhite,
                size: Spacing.font(2.2),
              ),
            ),
          ),
        ),
        Spacing.y(0.5),
        Text(
          label,
          style: TextStyle(
            fontSize: Spacing.font(1.2),
            color: AppColors.kBlack,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
