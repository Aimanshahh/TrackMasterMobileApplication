import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/models/devices/device_summary_data.dart';

// Component imports
import 'package:track_master/screens/vehicle_summary/components/vehicle_summary_appbar.dart';
import 'package:track_master/screens/vehicle_summary/components/vehicle_hero_header.dart';
import 'package:track_master/screens/vehicle_summary/components/vs_time_row.dart';
import 'package:track_master/screens/vehicle_summary/components/vs_drive_fuel.dart';
import 'package:track_master/screens/vehicle_summary/components/vs_states_section.dart';
import 'package:track_master/screens/vehicle_summary/components/vs_control_pannel.dart';

class VehicleSummaryScreen extends StatefulWidget {
  final DeviceModel? device;

  const VehicleSummaryScreen({super.key, this.device});

  @override
  State<VehicleSummaryScreen> createState() => _VehicleSummaryScreenState();
}

class _VehicleSummaryScreenState extends State<VehicleSummaryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSummary();
    });
  }

  void _loadSummary() {
    final VehiclesProvider vehiclesProvider = context.read<VehiclesProvider>();
    final DeviceModel? activeDevice;

    if (widget.device != null) {
      final int index = vehiclesProvider.displayedDevices
          .indexWhere((d) => d.id == widget.device!.id);
      activeDevice =
          index != -1 ? vehiclesProvider.displayedDevices[index] : widget.device;
    } else {
      activeDevice = vehiclesProvider.displayedDevices.isNotEmpty
          ? vehiclesProvider.displayedDevices.first
          : null;
    }

    if (activeDevice != null && activeDevice.id != null) {
      vehiclesProvider.fetchSummaryFor(activeDevice.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final VehiclesProvider vehiclesProvider = context.watch<VehiclesProvider>();
    final DeviceModel? activeDevice;

    if (widget.device != null) {
      final int index = vehiclesProvider.displayedDevices
          .indexWhere((d) => d.id == widget.device!.id);
      activeDevice =
          index != -1 ? vehiclesProvider.displayedDevices[index] : widget.device;
    } else {
      activeDevice = vehiclesProvider.displayedDevices.isNotEmpty
          ? vehiclesProvider.displayedDevices.first
          : null;
    }

    if (activeDevice == null) {
      return Scaffold(
        backgroundColor: AppColors.kWhite,
        appBar: AppBar(title: Text('vehicle_summary.title'.tr())),
        body: Center(child: Text('home.no_vehicles_found'.tr())),
      );
    }

    final DeviceSummaryData summary =
        vehiclesProvider.getSummaryFor(activeDevice.id ?? 0);
    final bool isLoadingSummary =
        vehiclesProvider.isLoadingSummaryFor(activeDevice.id ?? 0);

    return Scaffold(
      backgroundColor: AppColors.kScaffoldBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          VsAppBar(device: activeDevice),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // ── Hero card: location + status badge
                VsHeroHeader(device: activeDevice),
                Spacing.y(2.0),

                // ── Start / End time cards
                Padding(
                  padding: Spacing.h(4.0),
                  child: VsTimeRow(device: activeDevice),
                ),
                Spacing.y(2.0),

                // ── Drive & Fuel pills
                Padding(
                  padding: Spacing.h(4.0),
                  child: VsDriveFuelRow(device: activeDevice),
                ),
                Spacing.y(2.5),

                // ── Last-7-days stat grid
                Padding(
                  padding: Spacing.h(4.0),
                  child: VsStatsSection(
                    device: activeDevice,
                    summary: summary,
                    isLoading: isLoadingSummary,
                  ),
                ),
                Spacing.y(2.5),

                // ── Vehicle image + battery + today info + lock
                Padding(
                  padding: Spacing.h(4.0),
                  child: VsVehicleControlPanel(device: activeDevice),
                ),
                Spacing.y(4.0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
