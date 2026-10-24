import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/parking_guard_provider.dart';
import 'package:track_master/utils/app_snackbar.dart';

class ParkingBreachDialog extends StatelessWidget {
  const ParkingBreachDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final ParkingGuardProvider parkingGuard =
        context.watch<ParkingGuardProvider>();

    // The dialog is driven ONLY by the persisted "breached, awaiting decision"
    // state — never by comparing the live position with a zone.
    final List<ParkingGuardZone> awaiting = parkingGuard.awaitingDecisionZones;

    if (awaiting.isEmpty) {
      return const SizedBox.shrink();
    }

    final ParkingGuardZone zone = awaiting.first;
    final String vehicleName = zone.name;

    // Disabled while the existing engine command flow is still busy.
    final bool busy = context.select<LocationProvider, bool>(
      (l) => l.isSendingCommand || l.isConfirmingCommand,
    );

    return Material(
      color: AppColors.kBlack.withValues(alpha: 0.6),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.kBlack.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
                size: 52,
              ),
              const SizedBox(height: 12),
              Text(
                '$vehicleName has left the parking zone',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your vehicle has moved outside the 100m parking radius.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(
                          color: AppColors.kLighterGreyBorderColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: busy
                          ? null
                          : () async {
                              final ParkingGuardProvider parking =
                                  context.read<ParkingGuardProvider>();
                              final LocationProvider location =
                                  context.read<LocationProvider>();

                              // Stop this vehicle's alarm, delete all of its
                              // parking zones and clear its state.
                              final bool deleted =
                                  await parking.resolveDismiss(zone.deviceId);

                              if (!context.mounted) return;

                              if (deleted) {
                                AppSnackbar.show(
                                  context,
                                  isError: false,
                                  text: 'Parking zone removed',
                                  actionLabel: 'Guard again here',
                                  onAction: () {
                                    final DeviceModel? device =
                                        location.vehicleById(zone.deviceId);
                                    if (device != null && context.mounted) {
                                      parking.toggleParkingGuard(
                                        context,
                                        device: device,
                                      );
                                    }
                                  },
                                );
                              } else {
                                AppSnackbar.error(
                                  context,
                                  'Parking zone removed on this phone. '
                                  'Server cleanup will retry automatically.',
                                );
                              }
                            },
                      child: const Text(
                        'Dismiss',
                        style: TextStyle(
                          color: AppColors.kSubtitleColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: busy
                          ? null
                          : () async {
                              final LocationProvider location =
                                  context.read<LocationProvider>();
                              final ParkingGuardProvider parking =
                                  context.read<ParkingGuardProvider>();

                              final DeviceModel? vehicle =
                                  location.vehicleById(zone.deviceId);

                              if (vehicle == null) {
                                AppSnackbar.error(
                                  context,
                                  'Vehicle not available. Please try again.',
                                );
                                return;
                              }

                              // EXISTING engine command flow, unchanged — its
                              // success/failure result is only READ here.
                              final bool success = await location
                                  .sendDirectLockUnlock(context, vehicle, true);

                              if (success) {
                                await parking.cleanupAfterEngineKill(
                                  zone.deviceId,
                                );
                              }
                              // On failure the zone, the alarm and this dialog
                              // stay exactly as they are so the user can retry.
                            },
                      child: const Text(
                        'Engine Kill',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
