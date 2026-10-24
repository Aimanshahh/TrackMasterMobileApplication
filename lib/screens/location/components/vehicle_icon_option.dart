import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/spacing.dart';

/// A single row inside the icon-selection dialog.
/// Tapping it updates the vehicle icon via [LocationProvider] and closes
/// the dialog via [Nav.back()].
class VehicleIconOption extends StatelessWidget {
  final LocationProvider provider;
  final String displayName;
  final String iconType;
  final String assetPath;

  const VehicleIconOption({
    super.key,
    required this.provider,
    required this.displayName,
    required this.iconType,
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected =
        provider.selectedVehicle?.resolvedIconType == iconType;

    return InkWell(
      onTap: () async {
        Nav.back();
        await provider.updateVehicleIcon(context, iconType);
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: Spacing.hv(3.0, 1.3),
        margin: Spacing.v(0.6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.kPrimary.withValues(alpha: 0.08)
              : AppColors.kTransparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.kPrimary.withValues(alpha: 0.3)
                : AppColors.kTransparent,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: Center(
                child: Image.asset(
                  assetPath,
                  width: assetPath.contains('car2.png') ? 25 : 32,
                  height: assetPath.contains('car2.png') ? 25 : 32,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.directions_car_rounded,
                    color: isSelected ? AppColors.kPrimary : AppColors.kgrey,
                    size: 32,
                  ),
                ),
              ),
            ),
            Spacing.x(4.0),
            Text(
              displayName,
              style: TextStyle(
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.kPrimary : AppColors.kBlack,
                fontSize: Spacing.font(1.8),
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.kPrimary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
