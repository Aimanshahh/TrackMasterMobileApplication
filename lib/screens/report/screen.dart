import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/report/components/report_card.dart';
import 'package:track_master/screens/report/report_detail_screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/animations/animated_grid_cell.dart';

import 'package:provider/provider.dart';
import 'package:track_master/providers/report_provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ReportProvider>().fetchReportsData();
      }
    });
  }

  List<ReportItems> get options => [
    ReportItems('report.ignition_report'.tr(), Icons.power_settings_new_rounded, 30),
    ReportItems('report.general_information'.tr(), Icons.info_outline_rounded, 1),
    ReportItems('report.trip_report'.tr(), Icons.flight_rounded, 3),
    ReportItems('report.mileage_report'.tr(), Icons.speed_rounded, 4),
    ReportItems('report.daily_report'.tr(), Icons.calendar_today_rounded, 29),
    ReportItems('report.summary_report'.tr(), Icons.summarize_rounded, 2),
    ReportItems('report.over_speed_report'.tr(), Icons.timer_rounded, 5),
    ReportItems('report.geo_fence_report'.tr(), Icons.location_on_rounded, 7),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.kAppBackground,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              backgroundColor: AppColors.kAppBackground,
              surfaceTintColor: Colors.transparent,
              shadowColor: Colors.transparent,
              elevation: 0,
              pinned: true,
              automaticallyImplyLeading: false,
              centerTitle: true,
              toolbarHeight: SizeConfig.h(8.5),
              title: Text(
                'report.title'.tr(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.kBlack,
                ),
              ),
            ),
          ],
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: SizeConfig.w(4.0),
                vertical: SizeConfig.h(2.0),
              ),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: SizeConfig.w(3.5),
                  mainAxisSpacing: SizeConfig.h(1.75),
                  childAspectRatio: 1.0,
                ),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options[index];
                  return AnimatedGridCell(
                    index: index,
                    child: ReportCard(
                      icon: option.icon,
                      label: option.label,
                      onTap: () {
                        Nav.to(ReportDetailScreen(
                          reportTitle: option.label,
                          apiTypeId: option.apiTypeId,
                        ));
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ReportItems {
  final String label;
  final IconData icon;
  final int apiTypeId;
  const ReportItems(this.label, this.icon, this.apiTypeId);
}
