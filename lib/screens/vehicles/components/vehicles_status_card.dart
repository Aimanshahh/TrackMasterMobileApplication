import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';

class StatusCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final bool isSelected;

  const StatusCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    // "No Data" ka number black dikhana hai, baaki colored
    final bool isNoData = title == 'No Data';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : AppColors.kGrey50.withValues(alpha: .3),
            width: isSelected ? 1.8 : 1.0,
          )),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: SizeConfig.h(1.2),
          horizontal: SizeConfig.w(1.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Colored circular icon
            Container(
              height: SizeConfig.s(7.0),
              width: SizeConfig.s(7.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
              child: Icon(
                Icons.directions_car_rounded,
                color: Colors.white,
                size: SizeConfig.s(3.5),
              ),
            ),
            SizedBox(height: SizeConfig.h(0.75)),
            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.3,
                fontWeight: FontWeight.w600,
                color: AppColors.kBlack,
              ),
            ),
            SizedBox(height: SizeConfig.h(0.4)),
            // Count number
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.9,
                fontWeight: FontWeight.bold,
                color: isNoData ? AppColors.kBlack : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
