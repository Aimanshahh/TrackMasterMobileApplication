import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/providers/share_location_provider.dart';
import 'package:track_master/screens/map_screen/components/share_location_bottom_sheet.dart';
import 'package:track_master/screens/location/components/map_type_bottom_sheet.dart';
import 'package:track_master/screens/location/components/eta_destination_bottom_sheet.dart'; // NEW import
import 'package:track_master/screens/location/components/fleet_filter_bottom_sheet.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


class RightFloatingActions extends StatelessWidget {
  const RightFloatingActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, child) {
        final vehicle = provider.selectedVehicle;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
           // NEW — Fleet Filter Button
_buildToggleIcon(
  icon: Icons.filter_alt_rounded,
  isActive: provider.isFleetFilterMode,
  onTap: () => FleetFilterBottomSheet.show(context),
),
Spacing.y(1.2),

// existing — unchanged
_buildMapTypeButton(context, provider),
Spacing.y(1.2),

            

// NEW — ETA Destination Button
            _buildToggleIcon(
              icon: Icons.alt_route_rounded,
              isActive: false,
              onTap: () {
                if (vehicle == null) {
                  AppSnackbar.error(context, 'Please select a vehicle first.');
                  return;
                }
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.kTransparent,
                  builder: (context) => const EtaDestinationBottomSheet(),
                );
              },
            ),
            Spacing.y(2.5),
            // Traffic Toggle
            _buildToggleIcon(
              icon: Icons.traffic_rounded,
              isActive: provider.rightTrafficActive,
              onTap: () => provider.toggleRightTraffic(),
            ),
            Spacing.y(1.2),

            // Recenter / Follow Button — always re-enables tracking
            _buildToggleIcon(
              icon: Icons.gps_fixed_rounded,
              isActive: provider.rightPersonActive,
              onTap: () {
                if (vehicle == null) {
                  AppSnackbar.error(context, 'Please select a vehicle first.');
                } else {
                  // Always re-enable follow mode; onRecenter handles the camera.
                  if (provider.onRecenter != null) {
                    provider.onRecenter!();
                  } else {
                    AppSnackbar.error(context, 'Map not initialized yet.');
                  }
                }
              },
            ),
            Spacing.y(1.2),

            // Share Coordinates Button
            _buildToggleIcon(
              icon: Icons.share_rounded,
              isActive: provider.rightShareActive,
              onTap: () {
                if (vehicle == null) {
                  AppSnackbar.error(context, 'Please select a vehicle first.');
                  return;
                }
                final shareLocationProvider =
                    context.read<ShareLocationProvider>();
                shareLocationProvider.selectDeviceId(vehicle.id);
                shareLocationProvider.resetState();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.kTransparent,
                  builder: (context) => const ShareLocationBottomSheet(),
                );
              },
            ),
            Spacing.y(2.5),

            // Zoom Controls
            _buildZoomButton(
              icon: Icons.add,
              onTap: () {
                if (provider.onZoomIn != null) {
                  provider.onZoomIn!();
                }
              },
            ),
            Spacing.y(0.8),
            _buildZoomButton(
              icon: Icons.remove,
              onTap: () {
                if (provider.onZoomOut != null) {
                  provider.onZoomOut!();
                }
              },
            ),
          ],
        );
      },
    );
  }

  /// Builds the map type selection button.
  /// Tapping opens the MapTypeBottomSheet.
  Widget _buildMapTypeButton(BuildContext context, LocationProvider provider) {
    final IconData icon;
    final String tooltip;

    // Determine the icon and label based on the currently active mode.
    if (provider.mapProviderType == MapProviderType.osm) {
      icon = Icons.public_rounded;
      tooltip = 'OpenStreetMap';
    } else if (provider.mapType == MapType.normal && provider.is2DMode) {
      icon = Icons.map_rounded;
      tooltip = 'Default Map';
    } else if (provider.mapType == MapType.terrain) {
      icon = Icons.square_outlined;
      tooltip = '2D Map';
    } else if (provider.mapType == MapType.normal && !provider.is2DMode) {
      icon = Icons.view_in_ar_rounded;
      tooltip = '3D Map';
    } else if (provider.mapType == MapType.satellite) {
      icon = Icons.satellite_alt_rounded;
      tooltip = 'Satellite Map';
    } else {
      icon = Icons.layers_rounded;
      tooltip = 'Map Type';
    }

    return ZoomTapWidget(
      onTap: () => MapTypeBottomSheet.show(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: SizeConfig.s(10.5),
            width: SizeConfig.s(10.5),
            decoration: BoxDecoration(
              color: AppColors.kPrimary,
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
                color: AppColors.kWhite,
                size: Spacing.font(2.2),
              ),
            ),
          ),
          SizedBox(height: SizeConfig.h(0.3)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.w(1.5),
              vertical: SizeConfig.h(0.2),
            ),
            decoration: BoxDecoration(
              color: AppColors.kPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              tooltip,
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 0.9,
                fontWeight: FontWeight.w700,
                color: AppColors.kPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleIcon({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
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

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        height: SizeConfig.s(9.5),
        width: SizeConfig.s(9.5),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(10),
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
          child: Icon(
            icon,
            color: AppColors.kPrimary,
            size: Spacing.font(2.2),
          ),
        ),
      ),
    );
  }
}