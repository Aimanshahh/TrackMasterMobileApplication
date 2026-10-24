import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:shimmer/shimmer.dart';
import 'package:track_master/utils/size_config.dart';

/// Scrollable horizontal list of all necessary vehicle status filter pills.
///
/// Follows strict master developer rules:
///   - Reusable widget with Selector for selective rebuild
///   - Removed sort/swap button as requested
///   - Fully functional status filters (All, Running, Idle, Stopped, Online, Offline)
class HorizontalVehicleList extends StatelessWidget {
  const HorizontalVehicleList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VehiclesProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const _ShimmerHorizontalList();
        }
        final activeFilter = provider.statusFilter;

        final int totalCount = provider.allDevices.length;
        final int runningCount = provider.allDevices
            .where((d) => d.status == VehicleStatus.running)
            .length;
        final int idleCount = provider.allDevices
            .where((d) => d.status == VehicleStatus.idle)
            .length;
        final int stoppedCount = provider.allDevices
            .where((d) => d.status == VehicleStatus.stopped)
            .length;
        final int onlineCount = provider.allDevices
            .where((d) => d.status != VehicleStatus.noData)
            .length;
        final int offlineCount = provider.allDevices
            .where((d) => d.status == VehicleStatus.noData)
            .length;

        // Formats counts to double-digits (e.g. 05)
        String fmt(int count) => count < 10 ? '0$count' : '$count';

        final List<_FilterPillData> items = [
          _FilterPillData(
            filterKey: 'All Vehicles',
            label: 'vehicles.filter_all'.tr(),
            countStr: fmt(totalCount),
            selectedBg: AppColors.kLightRedBg,
            selectedText: AppColors.kPrimary,
            selectedBadgeBg: AppColors.kPrimary,
            selectedBadgeText: AppColors.kWhite,
          ),
          _FilterPillData(
            filterKey: 'Running',
            label: 'vehicles.filter_running'.tr(),
            countStr: fmt(runningCount),
            selectedBg: AppColors.klightGreenColor.withValues(alpha: 0.12),
            selectedText: AppColors.klightGreenColor,
            selectedBadgeBg: AppColors.klightGreenColor,
            selectedBadgeText: AppColors.kWhite,
          ),
          _FilterPillData(
            filterKey: 'Idle',
            label: 'vehicles.filter_idle'.tr(),
            countStr: fmt(idleCount),
            selectedBg: AppColors.korangelight.withValues(alpha: 0.12),
            selectedText: AppColors.korangelight,
            selectedBadgeBg: AppColors.korangelight,
            selectedBadgeText: AppColors.kWhite,
          ),
          _FilterPillData(
            filterKey: 'Stopped',
            label: 'vehicles.filter_stopped'.tr(),
            countStr: fmt(stoppedCount),
            selectedBg: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.4),
            selectedText: AppColors.kSubtitleColor,
            selectedBadgeBg: AppColors.kSubtitleColor,
            selectedBadgeText: AppColors.kWhite,
          ),
          _FilterPillData(
            filterKey: 'Online',
            label: 'vehicles.filter_online'.tr(),
            countStr: fmt(onlineCount),
            selectedBg: AppColors.klightGreenColor.withValues(alpha: 0.12),
            selectedText: AppColors.klightGreenColor,
            selectedBadgeBg: AppColors.klightGreenColor.withValues(alpha: 0.2),
            selectedBadgeText: AppColors.klightGreenColor,
          ),
          _FilterPillData(
            filterKey: 'Offline',
            label: 'vehicles.filter_offline'.tr(),
            countStr: fmt(offlineCount),
            selectedBg: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.4),
            selectedText: AppColors.kSubtitleColor,
            selectedBadgeBg: AppColors.kLighterGreyBorderColor,
            selectedBadgeText: AppColors.kBlack,
          ),
        ];

        return Padding(
          padding: Spacing.hv(4.0, 1.5),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: items.map((item) {
                final bool isSelected =
                    (activeFilter == null && item.filterKey == 'All Vehicles') ||
                        (activeFilter == item.filterKey);

                return Padding(
                  padding: Spacing.only(right: 2.0),
                  child: ZoomTapWidget(
                    onTap: () => provider.setStatusFilter(item.filterKey),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: Spacing.hv(3.0, 1.0),
                      decoration: BoxDecoration(
                        color: isSelected ? item.selectedBg : AppColors.kWhite,
                        borderRadius: Spacing.radius(5.0),
                        border: Border.all(
                          color: isSelected
                              ? item.selectedText.withValues(alpha: 0.2)
                              : AppColors.kLighterGreyBorderColor.withValues(alpha: 0.6),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Left color indicator dot for statuses
                          if (item.filterKey == 'Online' || item.filterKey == 'Running') ...[
                            Container(
                              width: Spacing.icon(2.0),
                              height: Spacing.icon(2.0),
                              decoration: const BoxDecoration(
                                color: AppColors.klightGreenColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Spacing.x(1.5),
                          ] else if (item.filterKey == 'Idle') ...[
                            Container(
                              width: Spacing.icon(2.0),
                              height: Spacing.icon(2.0),
                              decoration: const BoxDecoration(
                                color: AppColors.korangelight,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Spacing.x(1.5),
                          ] else if (item.filterKey == 'Offline' || item.filterKey == 'Stopped') ...[
                            Container(
                              width: Spacing.icon(2.0),
                              height: Spacing.icon(2.0),
                              decoration: const BoxDecoration(
                                color: AppColors.kgrey,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Spacing.x(1.5),
                          ],
                          Text(
                            item.label,
                            style: TextStyle(
                              color: isSelected ? item.selectedText : AppColors.kBlack,
                              fontSize: Spacing.font(1.5),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Spacing.x(2.5),
                          // Count badge
                          Container(
                            padding: Spacing.hv(1.5, 0.4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? item.selectedBadgeBg
                                  : AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
                              borderRadius: Spacing.radius(3.0),
                            ),
                            child: Text(
                              item.countStr,
                              style: TextStyle(
                                color: isSelected
                                    ? item.selectedBadgeText
                                    : AppColors.kSubtitleColor,
                                fontSize: Spacing.font(1.2),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}

class _ShimmerHorizontalList extends StatelessWidget {
  const _ShimmerHorizontalList();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.kLightGreyBg,
      highlightColor: AppColors.kWhite,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: SizeConfig.w(3.5)),
        child: Row(
          children: List.generate(4, (index) {
            return Container(
              margin: EdgeInsets.only(right: SizeConfig.w(2.5)),
              width: SizeConfig.w(28.0),
              height: SizeConfig.h(4.5),
              decoration: BoxDecoration(
                color: AppColors.kWhite,
                borderRadius: BorderRadius.circular(20),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _FilterPillData {
  final String filterKey;
  final String label;
  final String countStr;
  final Color selectedBg;
  final Color selectedText;
  final Color selectedBadgeBg;
  final Color selectedBadgeText;

  const _FilterPillData({
    required this.filterKey,
    required this.label,
    required this.countStr,
    required this.selectedBg,
    required this.selectedText,
    required this.selectedBadgeBg,
    required this.selectedBadgeText,
  });
}
