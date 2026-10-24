import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// A horizontally-scrollable chip row that lets the user switch the tracked
/// vehicle without ever opening the side drawer.
///
/// Senior Flutter pattern:
///  - Decoupled from the drawer — drawer can remain for other settings.
///  - Reads & writes only through [LocationProvider] (single source of truth).
///  - Animated selection indicator so the active chip is immediately obvious.
///  - Uses [ScrollController] with [initialScrollOffset] so the selected chip
///    is always roughly visible when the screen opens.
class VehicleSelectorBar extends StatelessWidget {
  const VehicleSelectorBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, _) {
        final vehicles = provider.vehicles;
        final selected = provider.selectedVehicle;

        return SizedBox(
          height: SizeConfig.h(4.8),
          child: ListView.separated(
            controller: provider.selectorScrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: SizeConfig.w(1.0)),
            itemCount: vehicles.length,
            separatorBuilder: (_, __) => Spacing.x(2.0),
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              final isSelected = selected?.id == vehicle.id;

              return _VehicleChip(
                vehicle: vehicle,
                isSelected: isSelected,
                onTap: () => provider.selectVehicle(vehicle),
              );
            },
          ),
        );
      },
    );
  }
}

class _VehicleChip extends StatelessWidget {
  final DeviceModel vehicle;
  final bool isSelected;
  final VoidCallback onTap;

  const _VehicleChip({
    required this.vehicle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String displayName =
        (vehicle.plateNumber != null && vehicle.plateNumber!.isNotEmpty)
            ? vehicle.plateNumber!
            : vehicle.name;

    return ZoomTapWidget(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.2),
          vertical: SizeConfig.h(0.55),
        ),
        decoration: BoxDecoration(
          color: isSelected ? null : AppColors.kWhite,
          gradient: isSelected ? AppColors.kHeaderGradient : null,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppColors.kGrey50.withValues(alpha: 0.4),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.kPrimary.withValues(alpha: 0.28)
                  : AppColors.kBlack.withValues(alpha: 0.08),
              blurRadius: isSelected ? 10 : 6,
              spreadRadius: 0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // License plate text
            Text(
              displayName,
              style: TextStyle(
                fontSize: Spacing.font(1.3),
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.kWhite : AppColors.kBlack,
                letterSpacing: 0.3,
              ),
            ),
            // Active pulse dot
            if (isSelected) ...[
              Spacing.x(1.5),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.kWhite.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
