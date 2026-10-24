import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class FleetFilterBottomSheet extends StatelessWidget {
  const FleetFilterBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.kTransparent,
      builder: (_) => const FleetFilterBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, _) {
        return Container(
          padding: Spacing.all(4.0).copyWith(
            bottom: Spacing.hv(4.0, 1.2).bottom +
                MediaQuery.of(context).padding.bottom +
                SizeConfig.h(1.5),
          ),
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: Spacing.radiusOnly(topLeft: 6.0, topRight: 6.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: SizeConfig.w(10.0),
                  height: SizeConfig.h(0.5),
                  decoration: BoxDecoration(
                    color: AppColors.kgrey.withValues(alpha: 0.5),
                    borderRadius: Spacing.radius(3.0),
                  ),
                ),
              ),
              Spacing.y(1.5),
              Text(
                'Vehicle Filter',
                style: TextStyle(
                  fontSize: Spacing.font(2.2),
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                ),
              ),
              Spacing.y(1.5),

              _FilterOption(
                label: 'All',
                count: provider.fleetAllCount,
                dotColor: null,
                isSelected: provider.isFleetFilterMode &&
                    provider.fleetStatusFilter == null,
                onTap: () {
                  provider.setFleetFilter(null);
                  Navigator.of(context).pop();
                },
              ),
              _FilterOption(
                label: 'Running',
                count: provider.fleetRunningCount,
                dotColor: AppColors.klightGreenColor,
                isSelected: provider.fleetStatusFilter == VehicleStatus.running,
                onTap: () {
                  provider.setFleetFilter(VehicleStatus.running);
                  Navigator.of(context).pop();
                },
              ),
              _FilterOption(
                label: 'Idle',
                count: provider.fleetIdleCount,
                dotColor: AppColors.korangelight,
                isSelected: provider.fleetStatusFilter == VehicleStatus.idle,
                onTap: () {
                  provider.setFleetFilter(VehicleStatus.idle);
                  Navigator.of(context).pop();
                },
              ),
              _FilterOption(
                label: 'Stopped',
                count: provider.fleetStoppedCount,
                dotColor: AppColors.kRed,
                isSelected: provider.fleetStatusFilter == VehicleStatus.stopped,
                onTap: () {
                  provider.setFleetFilter(VehicleStatus.stopped);
                  Navigator.of(context).pop();
                },
              ),
              _FilterOption(
                label: 'Offline',
                count: provider.fleetOfflineCount,
                dotColor: AppColors.kgrey,
                isSelected: provider.fleetStatusFilter == VehicleStatus.noData,
                onTap: () {
                  provider.setFleetFilter(VehicleStatus.noData);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterOption extends StatelessWidget {
  final String label;
  final int count;
  final Color? dotColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterOption({
    required this.label,
    required this.count,
    required this.dotColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: Spacing.radius(3.0),
      child: Container(
        margin: EdgeInsets.only(bottom: SizeConfig.h(1.0)),
        padding: Spacing.hv(3.0, 1.5),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.kPrimary.withValues(alpha: 0.10)
              : AppColors.kWhite,
          borderRadius: Spacing.radius(3.0),
          border: Border.all(
            color: isSelected
                ? AppColors.kPrimary
                : AppColors.kLighterGreyBorderColor,
          ),
        ),
        child: Row(
          children: [
            if (dotColor != null) ...[
              Container(
                width: SizeConfig.s(2.2),
                height: SizeConfig.s(2.2),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              Spacing.x(2.5),
            ],
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: Spacing.font(1.8),
                  fontWeight: FontWeight.w600,
                  color: AppColors.kBlack,
                ),
              ),
            ),
            Text(
              '($count)',
              style: TextStyle(
                fontSize: Spacing.font(1.6),
                fontWeight: FontWeight.bold,
                color: AppColors.kSubtitleColor,
              ),
            ),
            if (isSelected) ...[
              Spacing.x(2.0),
              Icon(Icons.check_circle_rounded,
                  color: AppColors.kPrimary, size: Spacing.font(2.0)),
            ],
          ],
        ),
      ),
    );
  }
}