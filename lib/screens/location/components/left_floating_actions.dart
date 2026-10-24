import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/screens/playback/screen.dart';
import 'package:track_master/screens/send_command/screen.dart';
import 'package:track_master/screens/vehicle_summary/screen.dart';
import 'package:track_master/providers/parking_guard_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/utils/app_snackbar.dart';

class LeftFloatingActions extends StatelessWidget {
  const LeftFloatingActions({super.key});

  @override
  Widget build(BuildContext context) {
    final isProcessing = context.watch<ParkingGuardProvider>().isProcessingLock;

    return Consumer<LocationProvider>(
      builder: (context, provider, child) {
        final vehicle = provider.selectedVehicle;
        final bool isLocked = vehicle?.isLocked ?? false;
        // P button state is per vehicle: only the selected vehicle's own
        // zone is shown as active.
        final bool parkingActive = context.select<ParkingGuardProvider, bool>(
          (p) => p.isGuarded(vehicle?.id),
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lock/Unlock Button
            _buildToggleIcon(
              icon: isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
              isActive: isLocked,
              isRed: isLocked,
              onTap: () {
                if (vehicle == null) {
                  AppSnackbar.error(context, 'Please select a vehicle first.');
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SendCommandScreen()),
                  );
                }
              },
            ),
            Spacing.y(1.2),

            // Playback Button
            _buildToggleIcon(
              icon: Icons.play_arrow_rounded,
              isActive: provider.leftPlayActive,
              onTap: () {
                if (vehicle == null) {
                  AppSnackbar.error(context, 'Please select a vehicle first.');
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PlaybackScreen()),
                  );
                }
              },
            ),
            Spacing.y(1.2),

            // Chart / Summary Button
            _buildToggleIcon(
              icon: Icons.bar_chart_rounded,
              isActive: provider.leftChartActive,
              onTap: () {
                if (vehicle == null) {
                  AppSnackbar.error(context, 'Please select a vehicle first.');
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          VehicleSummaryScreen(device: vehicle),
                    ),
                  );
                }
              },
            ),
            Spacing.y(1.2),

            // Info Details Button
            _buildToggleIcon(
              icon: Icons.info_outline_rounded,
              isActive: provider.leftInfoActive,
              onTap: () {
                if (vehicle == null) {
                  AppSnackbar.error(context, 'Please select a vehicle first.');
                } else {
                  provider.toggleLeftInfo();
                  _showInfoDialog(context, vehicle);
                }
              },
            ),
            Spacing.y(1.2),

            // Parking Guard Button
            _buildToggleIcon(
              icon: isProcessing
                  ? Icons.hourglass_empty
                  : Icons.local_parking_rounded,
              isActive: parkingActive,
              onTap: () {
                if (isProcessing) return;
                context.read<ParkingGuardProvider>().toggleParkingGuard(
                      context,
                      device: vehicle,
                    );
              },
            ),
            Spacing.y(1.5),

            // Speed circular indicator
            _buildSpeedIndicator(vehicle),
          ],
        );
      },
    );
  }

  Widget _buildToggleIcon({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    bool isRed = false,
  }) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        height: SizeConfig.s(10.5),
        width: SizeConfig.s(10.5),
        decoration: BoxDecoration(
          color: isActive ? AppColors.kPrimary : AppColors.kWhite,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.kBlack.withValues(alpha: 0.15),
              blurRadius: 6,
              spreadRadius: 1,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            icon,
            color: isActive ? AppColors.kWhite : AppColors.kPrimary,
            size: Spacing.font(2.2),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedIndicator(dynamic vehicle) {
    final double speed = vehicle?.currentSpeed ?? 0.0;
    final String unit = vehicle?.speedUnit ?? "km/h";

    return Container(
      height: SizeConfig.s(13.0),
      width: SizeConfig.s(13.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.klightGreenColor,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.12),
            blurRadius: 6,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              speed.round().toString(),
              style: TextStyle(
                fontSize: Spacing.font(1.8),
                fontWeight: FontWeight.bold,
                color: AppColors.kBlack,
              ),
            ),
            Text(
              unit,
              style: TextStyle(
                fontSize: Spacing.font(0.95),
                fontWeight: FontWeight.w600,
                color: AppColors.kborderGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, dynamic vehicle) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.kWhite,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: AppColors.kPrimary, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'vehicles.vehicle_details'.tr(),
                      style: const TextStyle(
                        color: AppColors.kdimblueColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(
                    height: 1, color: AppColors.kLighterGreyBorderColor),
                const SizedBox(height: 16),
                _buildInfoRow('vehicles.name'.tr(), vehicle.name),
                _buildInfoRow('vehicles.plate_number'.tr(), vehicle.plateNumber),
                _buildInfoRow('vehicles.sim_number'.tr(), vehicle.simNumber),
                _buildInfoRow('vehicles.imei'.tr(), vehicle.imei),
                _buildInfoRow('vehicles.protocol'.tr(), vehicle.protocol),
                _buildInfoRow('vehicles.owner'.tr(), vehicle.objectOwner),
                _buildInfoRow('vehicles.notes'.tr(), vehicle.additionalNotes),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.kPrimary,
                    ),
                    child: Text(
                      'vehicles.close'.tr(),
                      style:
                          const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    final String val = (value == null ||
            value.trim().isEmpty ||
            value == "null" ||
            value == "-")
        ? "-"
        : value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                  fontSize: 13)),
          Spacing.x(2.0),
          Flexible(
            child: Text(
              val,
              textAlign: TextAlign.end,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                  fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}
