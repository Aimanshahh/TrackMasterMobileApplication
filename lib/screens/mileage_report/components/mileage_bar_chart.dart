import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class MileageBarChart extends StatelessWidget {
  const MileageBarChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.h(38.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppColors.kWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.04),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.4),
        ),
      ),
      padding: Spacing.hv(4.0, 3.0),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 500,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  const style = TextStyle(
                    color: AppColors.kHintIconColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  );
                  switch (value.toInt()) {
                    case 0:
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('weekdays.sat'.tr(), style: style),
                      );
                    case 1:
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('weekdays.sun'.tr(), style: style),
                      );
                    case 2:
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('weekdays.mon'.tr(), style: style),
                      );
                    case 3:
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('weekdays.tue'.tr(), style: style),
                      );
                    case 4:
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('weekdays.wed'.tr(), style: style),
                      );
                    case 5:
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('weekdays.thu'.tr(), style: style),
                      );
                    case 6:
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text('weekdays.fri'.tr(), style: style),
                      );
                    default:
                      return const Text('');
                  }
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
                interval: 100,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      color: AppColors.kHintIconColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 100,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.3),
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: _getBarGroups(),
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBarGroups() {
    return [
      // Sat: Single blue bar
      BarChartGroupData(
        x: 0,
        barRods: [
          BarChartRodData(
            toY: 480,
            color: AppColors.referEmailBlue,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
      // Sun: Single cyan bar
      BarChartGroupData(
        x: 1,
        barRods: [
          BarChartRodData(
            toY: 260,
            color: AppColors.kCyan,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
      // Mon: Blue and Pink bars side-by-side
      BarChartGroupData(
        x: 2,
        barRods: [
          BarChartRodData(
            toY: 360,
            color: AppColors.referEmailBlue,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
          BarChartRodData(
            toY: 120,
            color: AppColors.pinkColor,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
      // Tue: Empty
      BarChartGroupData(
        x: 3,
        barRods: [],
      ),
      // Wed: Blue and Cyan bars side-by-side
      BarChartGroupData(
        x: 4,
        barRods: [
          BarChartRodData(
            toY: 340,
            color: AppColors.referEmailBlue,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
          BarChartRodData(
            toY: 270,
            color: AppColors.kCyan,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
      // Thu: Blue and Pink bars side-by-side
      BarChartGroupData(
        x: 5,
        barRods: [
          BarChartRodData(
            toY: 360,
            color: AppColors.referEmailBlue,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
          BarChartRodData(
            toY: 120,
            color: AppColors.pinkColor,
            width: 10,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
      // Fri: Empty
      BarChartGroupData(
        x: 6,
        barRods: [],
      ),
    ];
  }
}
