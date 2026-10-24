import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:track_master/utils/size_config.dart';

class CustomSfCircularChart extends StatelessWidget {
  const CustomSfCircularChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SizeConfig.h(26.0),
      child: SfCircularChart(
        series: <CircularSeries>[
          DoughnutSeries<ChartData, String>(
            dataSource: getChartData(),
            xValueMapper: (ChartData data, _) => data.x,
            yValueMapper: (ChartData data, _) => data.y,
            pointColorMapper: (ChartData data, _) => data.color,
            pointRadiusMapper: (ChartData data, _) => data.pointRadius,
            innerRadius: '50%',
            dataLabelSettings: const DataLabelSettings(isVisible: false),
          )
        ],
        annotations: const <CircularChartAnnotation>[
          CircularChartAnnotation(
            widget: Text(
              '30',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<ChartData> getChartData() {
    return [
      ChartData('A', 30, '100%', const Color(0xFF19D5C6)),
      ChartData('B', 30, '90%', const Color(0xFFFF7BAC)),
      ChartData('C', 30, '80%', const Color(0xFFFFBA2E)),
      ChartData('D', 30, '70%', const Color(0xFF487FFF)),
    ];
  }
}

class ChartData {
  ChartData(this.x, this.y, this.pointRadius, this.color);
  final String x;
  final double y;
  final String pointRadius;
  final Color color;
}
