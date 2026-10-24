import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

/// A single stat card in the Travel Summary grid.
/// Shows a colored circular icon, a grey title, and a bold colored value.
class TravelSummaryStatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;

  const TravelSummaryStatCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.hv(3.0, 1.3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: Spacing.radius(3.0),
        border: Border.all(color: color.withValues(alpha: 0.18), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: Spacing.all(1.8),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.kWhite,
              size: Spacing.icon(4.0),
            ),
          ),
          Spacing.x(2.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Spacing.font(1.05),
                    color: AppColors.kgrey,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: Spacing.font(1.4),
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
