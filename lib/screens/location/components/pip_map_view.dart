import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';

/// Minimal, read-only map shown inside the Android Picture-in-Picture
/// window. No zoom controls, no toolbar, no chips — PiP windows are tiny
/// (~200x150dp) and the user cannot interact with them.
///
/// Shows whichever vehicle is currently selected in [LocationProvider].
/// If nothing is selected, falls back to a simple status card instead of
/// an empty map.
class PipMapView extends StatelessWidget {
  const PipMapView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, _) {
        final vehicle = provider.selectedVehicle;

        if (vehicle == null) {
          return Container(
            color: AppColors.kWhite,
            alignment: Alignment.center,
            child: const Text(
              'No vehicle selected',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          );
        }

        final LatLng position = provider.getCoordinatesForVehicle(vehicle);
        final String displayName =
            (vehicle.plateNumber != null && vehicle.plateNumber!.isNotEmpty)
                ? vehicle.plateNumber!
                : vehicle.name;

        return Stack(
          fit: StackFit.expand,
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: position,
                zoom: 15.0,
              ),
              markers: {
                Marker(
                  markerId: MarkerId(vehicle.id?.toString() ?? vehicle.name),
                  position: position,
                ),
              },
              zoomControlsEnabled: false,
              zoomGesturesEnabled: false,
              scrollGesturesEnabled: false,
              rotateGesturesEnabled: false,
              tiltGesturesEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              myLocationButtonEnabled: false,
              liteModeEnabled: true,
            ),
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.kBlack.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  displayName,
                  style: const TextStyle(
                    color: AppColors.kWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}