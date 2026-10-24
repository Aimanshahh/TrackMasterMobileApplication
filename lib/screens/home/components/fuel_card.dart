import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class FuelCard extends StatelessWidget {
  final String title;
  final String price;
  final Color color;
  final IconData icon;

  const FuelCard({
    super.key,
    required this.title,
    required this.price,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SizeConfig.w(35.0),
      padding: Spacing.all(4.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: Spacing.radius(3.0),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.kWhite,
              fontSize: Spacing.font(2.25),
              fontWeight: FontWeight.bold,
            ),
          ),
          Icon(
            icon,
            size: Spacing.icon(10.0),
            color: AppColors.kWhite,
          ),
          Spacing.y(2.5),
          Text(
            price,
            style: TextStyle(
              color: AppColors.kWhite,
              fontSize: Spacing.font(2.0),
            ),
          ),
        ],
      ),
    );
  }
}
