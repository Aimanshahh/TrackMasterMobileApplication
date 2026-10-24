import 'package:flutter/material.dart';
import 'package:floating/floating.dart';
import 'package:provider/provider.dart';

import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/parking_guard_provider.dart';

import 'package:track_master/screens/location/components/custom_map.dart';
import 'package:track_master/screens/location/components/location_appbar.dart';
import 'package:track_master/screens/location/components/map_drawer.dart';
import 'package:track_master/screens/location/components/vehicle_selector_bar.dart';
import 'package:track_master/screens/location/components/vehicle_status_panel.dart';
import 'package:track_master/screens/location/components/left_floating_actions.dart';
import 'package:track_master/screens/location/components/right_floating_actions.dart';
import 'package:track_master/screens/location/components/parking_breach_dialog.dart';
import 'package:track_master/screens/location/components/pip_map_view.dart'; // NEW import

import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  // NEW — Android-only PiP controller. No-op on iOS/other platforms;
  // the `floating` package itself guards platform checks internally.
  final Floating _floating = Floating();

  @override
  void initState() {
    super.initState();

    final vehiclesProvider = context.read<VehiclesProvider>();
    final locationProvider = context.read<LocationProvider>();
    final parkingGuardProvider = context.read<ParkingGuardProvider>();

    locationProvider.startTracking(
      vehiclesProvider,
      parkingGuardProvider,
    );

    // NEW — arm PiP so it triggers automatically when the user leaves the
    // app (home button / app switch) while this screen is on-screen.
    // This does not show anything by itself — PiPSwitcher below decides
    // what's rendered once PiP actually activates.
    _floating.enable(const OnLeavePiP(aspectRatio: Rational.vertical()));
  }

  @override
  void dispose() {
    // NEW — stop arming PiP once this screen is no longer active, so
    // leaving other screens doesn't unexpectedly trigger it.
    _floating.cancelOnLeavePiP();
    context.read<LocationProvider>().stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight =
        MediaQuery.of(context).padding.top;

    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      // NEW — PiPSwitcher renders childWhenEnabled once Android has
      // actually entered PiP mode, and childWhenDisabled the rest of the
      // time. The full Scaffold below is 100% unchanged from before.
      child: PiPSwitcher(
        childWhenDisabled: Scaffold(
          drawer: const MapDrawer(),
          body: Stack(
            children: [
              // ============================================================
              // GOOGLE MAP
              // ============================================================
              const Positioned.fill(
                child: CustomMap(),
              ),

              // ============================================================
              // LEFT FLOATING ACTIONS
              // ============================================================
              Positioned(
                left: SizeConfig.w(5.0),
                top: statusBarHeight + SizeConfig.h(14.5),
                child: const LeftFloatingActions(),
              ),

              // ============================================================
              // RIGHT FLOATING ACTIONS
              // ============================================================
              Positioned(
                right: SizeConfig.w(5.0),
                top: statusBarHeight + SizeConfig.h(14.5),
                child: const RightFloatingActions(),
              ),

              // ============================================================
              // TOP APP BAR + VEHICLE SELECTOR
              // ============================================================
              Positioned(
                top: statusBarHeight + SizeConfig.h(1.2),
                left: SizeConfig.w(5.0),
                right: SizeConfig.w(5.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LocationAppBar(),
                    Spacing.y(1.2),
                    const VehicleSelectorBar(),
                  ],
                ),
              ),

              // ============================================================
              // VEHICLE STATUS PANEL
              // ============================================================
              const Positioned.fill(
                child: VehicleStatusPanel(),
              ),

              // ============================================================
              // PARKING BREACH DIALOG
              // ============================================================
              const Positioned.fill(
                child: ParkingBreachDialog(),
              ),

              // Keep the tap-map controls above the map and all other
              // location-screen overlays so the selected point can be
              // confirmed before the route starts.
              Positioned.fill(
                child: Selector<LocationProvider, bool>(
                  selector: (_, provider) => provider.isTapMapMode,
                  builder: (context, isTapMapMode, _) {
                    if (!isTapMapMode) return const SizedBox.shrink();
                    return const TapMapOverlay();
                  },
                ),
              ),
            ],
          ),
        ),
        // NEW — minimal PiP content
        childWhenEnabled: const PipMapView(),
      ),
    );
  }
}