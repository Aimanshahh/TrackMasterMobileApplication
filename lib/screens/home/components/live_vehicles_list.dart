import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/screens/home/components/vehicle_list_tile.dart';
import 'package:track_master/screens/vehicle_summary/screen.dart';
import 'package:track_master/screens/vehicles/screen.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Shows the top 5 live vehicles from [VehiclesProvider.displayedDevices].
///
/// Uses [Selector] with a custom equality check so it only rebuilds when the
/// list or loading state actually changes.
///
/// Layout:
///   - Shimmer skeleton while [isLoading] is true
///   - Error / empty state when list is empty and not loading
///   - Up to 5 [VehicleListTile] rows
///   - "View All Vehicles →" button at the bottom
///
/// Rules:
///  - No business logic
///  - No setState / controllers
///  - Navigation via Nav.to() only
class LiveVehiclesList extends StatelessWidget {
  const LiveVehiclesList({super.key});

  static const int _maxPreview = 5;

  @override
  Widget build(BuildContext context) {
    return Selector<VehiclesProvider, _LiveVehiclesState>(
      selector: (_, p) => _LiveVehiclesState(
        isLoading: p.isLoading,
        devices: p.displayedDevices.take(_maxPreview).toList(),
        hasError: p.hasError,
      ),
      shouldRebuild: (prev, next) =>
          prev.isLoading != next.isLoading ||
          prev.hasError != next.hasError ||
          prev.devices.length != next.devices.length ||
          _listChanged(prev.devices, next.devices),
      builder: (context, state, _) {
        if (state.isLoading) {
          return const _VehicleLoadingSkeleton();
        }

        if (state.hasError || state.devices.isEmpty) {
          return _EmptyVehiclesState(hasError: state.hasError);
        }

        return Column(
          children: [
            ...state.devices.asMap().entries.map((entry) {
              return FadeInWidget(
                delay: entry.key * 80,
                duration: const Duration(milliseconds: 400),
                child: VehicleListTile(
                  device: entry.value,
                  onTap: () => Nav.to(
                    VehicleSummaryScreen(device: entry.value),
                  ),
                ),
              );
            }),
            Spacing.y(1.5),
            _ViewAllButton(),
          ],
        );
      },
    );
  }

  static bool _listChanged(
    List<DeviceModel> prev,
    List<DeviceModel> next,
  ) {
    if (prev.length != next.length) return true;
    for (int i = 0; i < prev.length; i++) {
      if (prev[i].id != next[i].id ||
          prev[i].deviceData?.speed != next[i].deviceData?.speed ||
          prev[i].status != next[i].status) {
        return true;
      }
    }
    return false;
  }
}

// ─── Selector data carrier ────────────────────────────────────────────────────

class _LiveVehiclesState {
  final bool isLoading;
  final List<DeviceModel> devices;
  final bool hasError;

  const _LiveVehiclesState({
    required this.isLoading,
    required this.devices,
    required this.hasError,
  });
}

// ─── Loading skeleton ─────────────────────────────────────────────────────────

class _VehicleLoadingSkeleton extends StatelessWidget {
  const _VehicleLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: Spacing.only(bottom: 2.5),
          height: SizeConfig.h(10.0),
          decoration: BoxDecoration(
            color: AppColors.kGreyFillColor,
            borderRadius: Spacing.radius(4.0),
          ),
        ),
      ),
    );
  }
}

// ─── Empty / Error state ──────────────────────────────────────────────────────

class _EmptyVehiclesState extends StatelessWidget {
  final bool hasError;

  const _EmptyVehiclesState({required this.hasError});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.all(6.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radius(4.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            hasError ? Icons.cloud_off_rounded : Icons.directions_car_outlined,
            size: Spacing.icon(12.0),
            color: AppColors.kgrey,
          ),
          Spacing.y(2.0),
          Text(
            hasError ? 'home.failed_to_load_vehicles'.tr() : 'home.no_vehicles_found'.tr(),
            style: TextStyle(
              color: AppColors.kSubtitleColor,
              fontSize: Spacing.font(1.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── View All button ──────────────────────────────────────────────────────────

class _ViewAllButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Nav.to(const VehiclesScreen()),
      child: Container(
        width: double.infinity,
        padding: Spacing.hv(0.0, 2.2),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.kPrimary, AppColors.kDriveEndRed],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: Spacing.radius(4.0),
          boxShadow: [
            BoxShadow(
              color: AppColors.kPrimary.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'home.view_all_vehicles'.tr(),
              style: TextStyle(
                color: AppColors.kWhite,
                fontSize: Spacing.font(1.85),
                fontWeight: FontWeight.w700,
              ),
            ),
            Spacing.x(2.0),
            Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.kWhite,
              size: Spacing.icon(4.5),
            ),
          ],
        ),
      ),
    );
  }
}
