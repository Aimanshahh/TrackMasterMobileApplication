import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/commands_provider.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/utils/app_snackbar.dart';

class EngineControlButtons extends StatelessWidget {
  const EngineControlButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final commandsProvider =
        Provider.of<CommandsProvider>(context, listen: false);

    return Consumer<LocationProvider>(
      builder: (context, locationProvider, child) {
        final vehicle = locationProvider.selectedVehicle;

        final bool killDisabled = locationProvider.isEngineKillDisabled;
        final bool resumeDisabled = locationProvider.isEngineResumeDisabled;
        final bool isConfirming = locationProvider.isConfirmingCommand;
        final int secondsElapsed = locationProvider.confirmationSecondsElapsed;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Stop Engine Column
            Column(
              children: [
                Opacity(
                  opacity: killDisabled ? 0.5 : 1.0,
                  child: ZoomTapWidget(
                    onTap: killDisabled
                        ? () {}
                        : () async {
                            if (vehicle == null) {
                              AppSnackbar.error(
                                  context, "Please select a vehicle first.");
                              return;
                            }
                            final success =
                                await locationProvider.sendDirectLockUnlock(
                              context,
                              vehicle,
                              true,
                            );
                            if (success) {
                              // Saved under THIS vehicle's history.
                              commandsProvider.stopEngine(vehicle.id);
                            }
                          },
                    child: Container(
                      width: SizeConfig.s(26.0),
                      height: SizeConfig.s(26.0),
                      decoration: const BoxDecoration(
                        color: AppColors.kPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: locationProvider.isLocking
                            ? const CircularProgressIndicator(
                                color: AppColors.kWhite,
                              )
                            : Icon(
                                Icons.power_settings_new_rounded,
                                color: AppColors.kWhite,
                                size: Spacing.font(6.5),
                              ),
                      ),
                    ),
                  ),
                ),
                Spacing.y(1.5),
                Text(
                  "Stop Engine",
                  style: TextStyle(
                    color: AppColors.kBlack,
                    fontSize: Spacing.font(1.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                // Live "Waiting... Ns" counter — only shown while this
                // specific command is awaiting device confirmation.
                if (isConfirming && locationProvider.isLocking) ...[
                  Spacing.y(0.5),
                  Text(
                    "Waiting... ${secondsElapsed}s",
                    style: TextStyle(
                      color: AppColors.kPrimary,
                      fontSize: Spacing.font(1.3),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),

            // Resume Engine Column
            Column(
              children: [
                Opacity(
                  opacity: resumeDisabled ? 0.5 : 1.0,
                  child: ZoomTapWidget(
                    onTap: resumeDisabled
                        ? () {}
                        : () async {
                            if (vehicle == null) {
                              AppSnackbar.error(
                                  context, "Please select a vehicle first.");
                              return;
                            }
                            final success =
                                await locationProvider.sendDirectLockUnlock(
                              context,
                              vehicle,
                              false,
                            );
                            if (success) {
                              // Saved under THIS vehicle's history.
                              commandsProvider.resumeEngine(vehicle.id);
                            }
                          },
                    child: Container(
                      width: SizeConfig.s(26.0),
                      height: SizeConfig.s(26.0),
                      decoration: const BoxDecoration(
                        color: AppColors.earnedPointsGreen,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: locationProvider.isUnlocking
                            ? const CircularProgressIndicator(
                                color: AppColors.kWhite,
                              )
                            : Icon(
                                Icons.power_settings_new_rounded,
                                color: AppColors.kWhite,
                                size: Spacing.font(6.5),
                              ),
                      ),
                    ),
                  ),
                ),
                Spacing.y(1.5),
                Text(
                  "Resume Engine",
                  style: TextStyle(
                    color: AppColors.kBlack,
                    fontSize: Spacing.font(1.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isConfirming && locationProvider.isUnlocking) ...[
                  Spacing.y(0.5),
                  Text(
                    "Waiting... ${secondsElapsed}s",
                    style: TextStyle(
                      color: AppColors.earnedPointsGreen,
                      fontSize: Spacing.font(1.3),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}