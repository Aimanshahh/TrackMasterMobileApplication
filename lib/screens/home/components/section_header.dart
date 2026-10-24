import 'package:flutter/material.dart';
import 'package:track_master/animations/slide_in_from_bottom_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

/// A styled section header used within the Home screen.
///
/// Displays a [title] on the left and an optional [trailing] widget on the right.
/// Wrapped in [SlideInFromBottomAnimation] for entry animation.
///
/// Rules:
///  - Pure display widget — no logic
///  - One class per file
class HomeSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final int animationDelay;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.animationDelay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SlideInFromBottomAnimation(
      delay: animationDelay,
      duration: const Duration(milliseconds: 400),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: Spacing.icon(1.0),
                height: Spacing.icon(4.5),
                decoration: BoxDecoration(
                  color: AppColors.kPrimary,
                  borderRadius: Spacing.radius(1.0),
                ),
              ),
              Spacing.x(2.0),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.kBlack,
                  fontSize: Spacing.font(2.2),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
