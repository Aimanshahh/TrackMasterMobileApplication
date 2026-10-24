import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class MileageStatsChart extends StatelessWidget {
  const MileageStatsChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SizeConfig.h(28.0),
      child: SfCircularChart(
        margin: EdgeInsets.zero,
        series: <CircularSeries>[
          DoughnutSeries<MileageChartData, String>(
            dataSource: _getChartData(),
            xValueMapper: (MileageChartData data, _) => data.day,
            yValueMapper: (MileageChartData data, _) => data.value,
            pointColorMapper: (MileageChartData data, _) => data.color,
            dataLabelMapper: (MileageChartData data, _) => data.day,
            dataLabelSettings: DataLabelSettings(
              isVisible: true,
              labelPosition: ChartDataLabelPosition.inside,
              textStyle: TextStyle(
                fontSize: Spacing.font(1.3),
                fontWeight: FontWeight.w600,
                color: AppColors.kWhite,
              ),
            ),
            innerRadius: '52%',
            strokeColor: AppColors.kWhite,
            strokeWidth: 2,
          )
        ],
        annotations: <CircularChartAnnotation>[
          CircularChartAnnotation(
            widget: Container(
              padding: Spacing.all(2.0),
              decoration: const BoxDecoration(
                color: AppColors.kWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: SizedBox(
                width: SizeConfig.s(18.0),
                height: SizeConfig.s(18.0),
                child: Center(
                  child: Text(
                    "Mileage\nStats",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Spacing.font(1.4),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kBlack,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<MileageChartData> _getChartData() {
    return [
      MileageChartData('Mon', 25, AppColors.kCyan),
      MileageChartData('Tue', 25, AppColors.pinkColor),
      MileageChartData('Thu', 25, AppColors.yellowishBrownColor),
      MileageChartData('Wed', 25, AppColors.skyBlueColor),
    ];
  }
}

class MileageChartData {
  final String day;
  final double value;
  final Color color;

  MileageChartData(this.day, this.value, this.color);
}
