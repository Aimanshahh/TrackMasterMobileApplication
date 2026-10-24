import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/constants/icons.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/screens/home/components/icon_text_container.dart';
import 'package:track_master/utils/size_config.dart';

class HorizontalScrollableList extends StatelessWidget {
  const HorizontalScrollableList({super.key});

  @override
  Widget build(BuildContext context) {
    final VehiclesProvider provider = context.watch<VehiclesProvider>();
    final summary = provider.statusSummary;

    final List<_OverviewItemData> items = [
      _OverviewItemData(
        image: AppIcons.all,
        label: 'Total on Map',
        value: summary.total.toString(),
        color: AppColors.referEmailBlue,
      ),
      _OverviewItemData(
        image: AppIcons.car,
        label: 'Moving on Map',
        value: summary.running.toString(),
        color: AppColors.earnedPointsGreen,
      ),
      _OverviewItemData(
        image: AppIcons.parking,
        label: 'Parked On Map',
        value: summary.stopped.toString(),
        color: AppColors.kPrimary,
      ),
    ];

    return SizedBox(
      height: SizeConfig.h(14.5),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return IconTextContainer(
            imageIcon: item.image,
            label: item.label,
            value: item.value,
            color: item.color,
          );
        },
      ),
    );
  }
}

class _OverviewItemData {
  final String image;
  final String label;
  final String value;
  final Color color;

  const _OverviewItemData({
    required this.image,
    required this.label,
    required this.value,
    required this.color,
  });
}
