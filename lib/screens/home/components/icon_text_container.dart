import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class IconTextContainer extends StatelessWidget {
  final String imageIcon;
  final Color color;
  final String label;
  final String value;

  const IconTextContainer({
    super.key,
    required this.imageIcon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.h(1.5),
      child: Container(
        width: SizeConfig.w(38.0),
        padding: Spacing.all(2.5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.kWhite.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    imageIcon,
                    height: SizeConfig.h(3.2),
                    width: SizeConfig.w(6.4),
                    color: AppColors.kWhite,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.directions_car_rounded,
                      color: AppColors.kWhite,
                      size: 20,
                    ),
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.kWhite,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            Spacing.y(1.5),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.kWhite,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
