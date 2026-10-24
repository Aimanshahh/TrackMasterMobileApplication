import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/mileage_report/components/mileage_header.dart';
import 'package:track_master/screens/mileage_report/components/mileage_stats_chart.dart';
import 'package:track_master/screens/mileage_report/components/mileage_report_info.dart';
import 'package:track_master/screens/mileage_report/components/mileage_bar_chart.dart';
import 'package:track_master/utils/spacing.dart';

class MileageReportScreen extends StatelessWidget {
  const MileageReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kAppBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: Spacing.hv(5.0, 2.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const MileageHeader(),
                Spacing.y(3.5),
                const MileageStatsChart(),
                Spacing.y(2.0),
                const MileageReportInfo(),
                Spacing.y(3.5),
                const MileageBarChart(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
