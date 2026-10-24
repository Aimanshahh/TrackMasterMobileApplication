import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class CustomLineChart extends StatelessWidget {
  const CustomLineChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.h(30.0),
      decoration: BoxDecoration(
        borderRadius: Spacing.radius(5.0),
        color: AppColors.kWhite,
        boxShadow: [
          BoxShadow(
            color: AppColors.kgrey.withValues(alpha: 0.2),
            spreadRadius: 3,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: Spacing.all(4.0),
      child: LineChart(
        LineChartData(
          backgroundColor: AppColors.kWhite,
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: AppColors.kTransparent),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 100,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.kgrey.withValues(alpha: 0.2),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  const style = TextStyle(color: AppColors.kGrey40, fontSize: 10);
                  switch (value.toInt()) {
                    case 0:
                      return Text('weekdays.sat'.tr(), style: style);
                    case 1:
                      return Text('weekdays.sun'.tr(), style: style);
                    case 2:
                      return Text('weekdays.mon'.tr(), style: style);
                    case 3:
                      return Text('weekdays.tue'.tr(), style: style);
                    case 4:
                      return Text('weekdays.wed'.tr(), style: style);
                    case 5:
                      return Text('weekdays.thu'.tr(), style: style);
                    case 6:
                      return Text('weekdays.fri'.tr(), style: style);
                    default:
                      return const Text('');
                  }
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: 100,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(color: AppColors.kGrey40, fontSize: 10),
                  );
                },
              ),
            ),
          ),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: 500,
          lineBarsData: [
            LineChartBarData(
              spots: [
                const FlSpot(0, 100),
                const FlSpot(1, 150),
                const FlSpot(2, 200),
                const FlSpot(3, 50),
                const FlSpot(4, 300),
                const FlSpot(5, 200),
                const FlSpot(6, 400),
              ],
              isCurved: true,
              gradient: LinearGradient(
                colors: [AppColors.kPrimary, AppColors.kPrimary.withValues(alpha: 0.1)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              barWidth: 5,
              isStrokeCapRound: true,
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.kPrimary.withValues(alpha: 0.3),
                    AppColors.kWhite.withValues(alpha: 0)
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
