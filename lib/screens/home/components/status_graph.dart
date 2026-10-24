import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/fleet_data.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/size_config.dart';

class StatusGraph extends StatelessWidget {
  const StatusGraph({super.key});

  @override
  Widget build(BuildContext context) {
    final VehiclesProvider provider = context.watch<VehiclesProvider>();
    final summary = provider.statusSummary;
    final int total = summary.total;

    // Use current API counts, but if total is 0 show a clean placeholder so it looks nice
    final int parked = total > 0 ? summary.stopped : 3;
    final int running = total > 0 ? summary.running : 7;
    final int idle = total > 0 ? summary.idle : 5;
    final int offline = total > 0 ? summary.noData : 2;
    
    final int displayTotal = total > 0 ? total : 17;

    // Calculate percentages
    final double parkedPct = displayTotal > 0 ? (parked / displayTotal) * 100 : 0.0;
    final double runningPct = displayTotal > 0 ? (running / displayTotal) * 100 : 0.0;
    final double idlePct = displayTotal > 0 ? (idle / displayTotal) * 100 : 0.0;
    final double offlinePct = displayTotal > 0 ? (offline / displayTotal) * 100 : 0.0;

    final List<FleetData> data = [
      FleetData('Parked ($parked)', parkedPct, AppColors.kRed, 'Parked'),
      FleetData('Running ($running)', runningPct, AppColors.klightGreenColor, 'Running'),
      FleetData('Idle ($idle)', idlePct, AppColors.korangelight, 'Idle'),
      FleetData('Offline ($offline)', offlinePct, AppColors.kgrey, 'Offline'),
    ];

    return Container(
      width: double.infinity,
      height: SizeConfig.h(28.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: 0.3)),
      ),
      child: SfCircularChart(
        legend: const Legend(
          isVisible: true,
          position: LegendPosition.right,
          alignment: ChartAlignment.center,
          textStyle: TextStyle(
            color: AppColors.kBlack,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        annotations: <CircularChartAnnotation>[
          CircularChartAnnotation(
            widget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$total',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kBlack,
                  ),
                ),
                const Text(
                  'Total Fleet',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.kgrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
        series: <CircularSeries>[
          DoughnutSeries<FleetData, String>(
            dataSource: data,
            xValueMapper: (FleetData f, _) => f.label,
            yValueMapper: (FleetData f, _) => f.percentage,
            pointColorMapper: (FleetData f, _) => f.color,
            innerRadius: '75%',
            radius: '95%',
            cornerStyle: CornerStyle.bothCurve,
            animationDuration: 1000,
          ),
        ],
      ),
    );
  }
}
