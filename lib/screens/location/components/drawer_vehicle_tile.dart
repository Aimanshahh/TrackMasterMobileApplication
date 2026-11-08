import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class DrawerVehicleTile extends StatelessWidget {
  final DeviceModel vehicle;
  final bool isSelected;
  final VoidCallback onTap;

  const DrawerVehicleTile({
    super.key,
    required this.vehicle,
    required this.isSelected,
    required this.onTap,
  });

  String _getVehicleIconAsset() {
    return vehicle.vehicleIconAsset;
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic Display Name (License plate or Name)
    final String displayName = (vehicle.plateNumber != null && vehicle.plateNumber!.isNotEmpty)
        ? vehicle.plateNumber!
        : vehicle.name;

    // Dynamic Type (SIM number or protocol)
    final String displayType = (vehicle.simNumber != null && vehicle.simNumber!.isNotEmpty)
        ? "SIM: ${vehicle.simNumber}"
        : "GPS Tracker";

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.5),
          vertical: SizeConfig.h(0.5),
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.kLightRedHighlight : AppColors.kWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.kPrimary.withValues(alpha: 0.5)
                : AppColors.kGrey50.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.kPrimary.withValues(alpha: 0.09),
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [
                  BoxShadow(
                    color: AppColors.kBlack.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(3.0),
            vertical: SizeConfig.h(1.3),
          ),
          child: Row(
            children: [
              // Vehicle thumbnail
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: SizeConfig.w(14),
                height: SizeConfig.h(5.8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.kLightRedBg
                      : AppColors.kLightGreyBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsets.all(SizeConfig.w(1.8)),
                child: Image.asset(
                  _getVehicleIconAsset(),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.directions_car_outlined,
                    color: AppColors.kborderGrey,
                  ),
                ),
              ),

              Spacing.x(3.0),

              // Text details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                              displayName,
                               maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                               style: TextStyle(
                              fontSize: Spacing.font(1.55),
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.kPrimary
                                  : AppColors.kBlack,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.kPrimary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Active',
                              style: TextStyle(
                                color: AppColors.kWhite,
                                fontSize: Spacing.font(1.0),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),

                    Spacing.y(0.35),

                    Row(
                      children: [
                        Icon(
                          Icons.directions_car_outlined,
                          size: Spacing.font(1.35),
                          color: AppColors.kborderGrey,
                        ),
                        Spacing.x(1.2),
                        Text(
                          displayType,
                          style: TextStyle(
                            fontSize: Spacing.font(1.3),
                            color: AppColors.kborderGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    Spacing.y(0.3),

                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: Spacing.font(1.35),
                          color: AppColors.kborderGrey,
                        ),
                        Spacing.x(1.2),
                        Expanded(
                          child: Text(
                            vehicle.displayAddress,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: Spacing.font(1.2),
                              color: AppColors.kborderGrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Selection indicator
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: isSelected
                    ? Icon(
                        Icons.radio_button_checked_rounded,
                        key: const ValueKey('checked'),
                        color: AppColors.kPrimary,
                        size: Spacing.font(2.0),
                      )
                    : Icon(
                        Icons.arrow_forward_ios_rounded,
                        key: const ValueKey('arrow'),
                        color: AppColors.kGrey50,
                        size: Spacing.font(1.5),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
