import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as osm;
import 'package:provider/provider.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/parking_guard_provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/location/components/osm_camera_controller.dart';

/// CustomMap renders the GoogleMap widget.
///
/// Architecture notes (performance-critical):
///   - The [GoogleMap] widget is created ONCE and never recreated.
///   - Markers are updated via [ValueListenableBuilder] so only the map's
///     marker layer is touched — the whole widget tree is NOT rebuilt.
///   - Parking circles use a [Selector] so they only trigger a rebuild
///     when the Set<Circle> actually changes.
///   - Follow mode (rightPersonActive) is disabled ONLY when the user
///     intentionally drags the map — detected via [onCameraMoveStarted]
///     combined with [isProgrammaticMove].
///   - Map ALWAYS stays north-up (bearing=0). Car marker rotation alone
///     shows the vehicle heading — this prevents the forward/backward
///     direction bug caused by fighting between camera bearing and
///     marker rotation.
class CustomMap extends StatefulWidget {
  const CustomMap({super.key});

  @override
  State<CustomMap> createState() => _CustomMapState();
}

class _CustomMapState extends State<CustomMap> with TickerProviderStateMixin {
  LocationProvider? _locationProvider;

  CameraPosition? _initialPosition;
  osm.LatLng? _osmInitialPosition;

  // OSM map controllers — created once, mirroring how the GoogleMap
  // controller is created once via onMapCreated below. Registered with
  // LocationProvider the same way setMapController() registers the
  // GoogleMapController.
  final fm.MapController _osmMapController = fm.MapController();
  OsmCameraController? _osmCameraController;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<LocationProvider>();
      provider.loadMarkerIcons();

      _osmCameraController = OsmCameraController(_osmMapController, this);
      provider.setOsmCameraController(_osmCameraController!);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _locationProvider = Provider.of<LocationProvider>(
      context,
      listen: false,
    );
  }

  @override
  void dispose() {
    _locationProvider?.mapController = null;
    if (_locationProvider?.osmCameraController == _osmCameraController) {
      _locationProvider?.osmCameraController = null;
    }
    _osmCameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<LocationProvider>();

    if (_initialPosition == null) {
      final vehicle = provider.selectedVehicle;

      _initialPosition = CameraPosition(
        target: vehicle != null
            ? provider.getCoordinatesForVehicle(vehicle)
            : const LatLng(33.6844, 73.0479),
        zoom: provider.currentZoom,
        bearing: 0.0,
        tilt: 0.0,
      );
      _osmInitialPosition = osm.LatLng(
        _initialPosition!.target.latitude,
        _initialPosition!.target.longitude,
      );
    }

    final mapProviderType = context.select<LocationProvider, MapProviderType>(
      (p) => p.mapProviderType,
    );

final parkingCircles = context.select<ParkingGuardProvider, Set<Circle>>(
  (p) => p.parkingGuardCircles,
);
    final mapType = context.select<LocationProvider, MapType>(
      (p) => p.mapType,
    );

    final trafficEnabled = context.select<LocationProvider, bool>(
      (p) => p.rightTrafficActive,
    );

    final bool isTapMapMode = context.select<LocationProvider, bool>(
      (p) => p.isTapMapMode,
    );

    final bool isRouteActive = context.select<LocationProvider, bool>(
      (p) => p.isRouteActive,
    );

    final LatLng? tapMapSelectedLocation =
        context.select<LocationProvider, LatLng?>(
      (p) => p.tapMapSelectedLocation,
    );

    final Set<Polyline> routePolylines = isRouteActive
        ? context.select<LocationProvider, Set<Polyline>>((p) {
            if (p.routePolylinePoints.isEmpty) {
              return const <Polyline>{};
            }

            return {
              Polyline(
                polylineId: const PolylineId('active_route'),
                points: p.routePolylinePoints,
                color: AppColors.kPrimary,
                width: 5,
              ),
            };
          })
        : const <Polyline>{};

    return Stack(
      children: [
        ValueListenableBuilder<Set<Marker>>(
          valueListenable: provider.markerListenable,
          builder: (context, markers, _) {
            // FIX:
            // `markers` is defined by ValueListenableBuilder, so the
            // combined marker set must be created inside this builder.
            final Set<Marker> mapMarkers = {
              ...markers,
              if (isTapMapMode && tapMapSelectedLocation != null)
                Marker(
                  markerId: const MarkerId('tap_map_destination'),
                  position: tapMapSelectedLocation,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueRed,
                  ),
                  infoWindow: const InfoWindow(
                    title: 'Selected destination',
                  ),
                ),
            };

            if (mapProviderType == MapProviderType.osm) {
              return _buildOsmMap(
                context: context,
                provider: provider,
                parkingCircles: parkingCircles,
                routePolylines: routePolylines,
                isTapMapMode: isTapMapMode,
                tapMapSelectedLocation: tapMapSelectedLocation,
              );
            }

            return GoogleMap(
              initialCameraPosition: _initialPosition!,
              markers: mapMarkers,
              circles: parkingCircles,
              polylines: routePolylines,
              mapType: mapType,
              trafficEnabled: trafficEnabled,
              myLocationEnabled: isRouteActive,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              compassEnabled: true,
              mapToolbarEnabled: false,
              tiltGesturesEnabled: true,
              rotateGesturesEnabled: true,
              scrollGesturesEnabled: true,
              zoomGesturesEnabled: true,

              onTap: (LatLng position) {
                if (provider.isTapMapMode) {
                  provider.setTapMapLocation(position);
                }
              },

              onCameraMoveStarted: () {
                if (!provider.isProgrammaticMove) {
                  provider.setUserInteracting(true);
                }
              },

              onCameraIdle: () {
                provider.isProgrammaticMove = false;
                provider.setUserInteracting(false);
                provider.refreshTapMapCenterLabel();
              },

              onCameraMove: (position) {
                provider.currentZoom = position.zoom;
                provider.currentMapCenter = position.target;

                if (provider.isTapMapMode) {
                  provider.updateTapMapCenter(position.target);
                }

                if (provider.isUserInteracting) {
                  provider.checkAndDisableFollowMode(
                    position.target,
                  );
                }
              },

              onMapCreated: (GoogleMapController controller) {
                provider.setMapController(controller);
              },
            );
          },
        ),

        // NOTE — the tap-map instructional banner and the route info card
        // used to render here, but this Stack is the FIRST child of
        // location_screen.dart's outer Stack, so LeftFloatingActions /
        // RightFloatingActions / the app bar (added later in that outer
        // Stack) always painted on top of them. They're now rendered by
        // TapMapOverlay()/RouteInfoCard() directly in location_screen.dart,
        // as the LAST children of the outer Stack, so they're always on top.
      ],
    );
  }

  /// OSM equivalent of the GoogleMap branch above. Pulls vehicle marker
  /// data from LocationProvider.osmVehicleMarkers (which is built from the
  /// exact same fleet/single-vehicle selection + live-animated positions
  /// as buildMarkers() uses for Google), so both maps always agree on
  /// what's shown — only the rendering technology differs.
  Widget _buildOsmMap({
    required BuildContext context,
    required LocationProvider provider,
    required Set<Circle> parkingCircles,
    required Set<Polyline> routePolylines,
    required bool isTapMapMode,
    required LatLng? tapMapSelectedLocation,
  }) {
    final vehicleMarkers = provider.osmVehicleMarkers;

    return fm.FlutterMap(
      mapController: _osmMapController,
      options: fm.MapOptions(
        initialCenter: _osmInitialPosition!,
        initialZoom: provider.currentZoom,
        onTap: (tapPosition, point) {
          if (provider.isTapMapMode) {
            provider.setTapMapLocation(LatLng(point.latitude, point.longitude));
          }
        },
        onMapEvent: (event) {
          final center = event.camera.center;
          final zoom = event.camera.zoom;

          provider.currentZoom = zoom;
          provider.currentMapCenter = LatLng(center.latitude, center.longitude);

          final bool isUserGesture = event.source == fm.MapEventSource.onDrag ||
              event.source == fm.MapEventSource.onMultiFinger ||
              event.source == fm.MapEventSource.flingAnimationController;

          if (isUserGesture) {
            provider.setUserInteracting(true);
            provider.isProgrammaticMove = false;
          }

          if (provider.isTapMapMode) {
            provider.updateTapMapCenter(LatLng(center.latitude, center.longitude));
          }

          if (provider.isUserInteracting) {
            provider.checkAndDisableFollowMode(
              LatLng(center.latitude, center.longitude),
            );
          }

          final bool isMoveEnd = event is fm.MapEventMoveEnd ||
              event is fm.MapEventFlingAnimationEnd ||
              event is fm.MapEventDoubleTapZoomEnd;
          if (isMoveEnd) {
            provider.setUserInteracting(false);
            provider.refreshTapMapCenterLabel();
          }
        },
      ),
      children: [
        // Base OSM raster tiles. Standard tile.openstreetmap.org usage
        // policy applies — for production volume, point this at your own
        // tile provider and set a real package name in userAgentPackageName.
        fm.TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.trackmaster.app',
          maxZoom: 19,
        ),

        // Parking-guard circles — same data source as the Google branch,
        // converted at this rendering boundary only.
        if (parkingCircles.isNotEmpty)
          fm.CircleLayer(
            circles: parkingCircles
                .map(
                  (c) => fm.CircleMarker(
                    point: osm.LatLng(c.center.latitude, c.center.longitude),
                    radius: c.radius,
                    useRadiusInMeter: true,
                    color: c.fillColor,
                    borderColor: c.strokeColor,
                    borderStrokeWidth: c.strokeWidth.toDouble(),
                  ),
                )
                .toList(),
          ),

        // Active route polyline — same points the Google branch draws,
        // whether they came from Google Directions or OSRM.
        if (routePolylines.isNotEmpty)
          fm.PolylineLayer(
            polylines: routePolylines
                .map(
                  (p) => fm.Polyline(
                    points: p.points
                        .map((pt) => osm.LatLng(pt.latitude, pt.longitude))
                        .toList(),
                    color: AppColors.kPrimary,
                    strokeWidth: 5,
                  ),
                )
                .toList(),
          ),

        // Vehicle markers.
        fm.MarkerLayer(
          markers: [
            for (final v in vehicleMarkers)
              fm.Marker(
                point: v.position,
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: Transform.rotate(
                  angle: v.headingDegrees * (3.1415926535 / 180.0),
                  child: Image.asset(
                    _assetForIconCategory(v.iconCategory),
                    width: 32,
                    height: 32,
                  ),
                ),
              ),
          ],
        ),

        // Tap-map destination pin — mirrors the red default marker added
        // in the Google branch above.
        if (isTapMapMode && tapMapSelectedLocation != null)
          fm.MarkerLayer(
            markers: [
              fm.Marker(
                point: osm.LatLng(
                  tapMapSelectedLocation.latitude,
                  tapMapSelectedLocation.longitude,
                ),
                width: 40,
                height: 40,
                alignment: Alignment.topCenter,
                child: const Icon(
                  Icons.location_pin,
                  color: Colors.red,
                  size: 40,
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// Mirrors LocationProvider.buildMarkers()'s icon fallback chain
  /// (markerIcons[cat] ?? bike-if-motorcycle ?? car), but resolves to an
  /// asset path since flutter_map markers are plain widgets, not
  /// BitmapDescriptors.
  String _assetForIconCategory(String category) {
    switch (category) {
      case 'revo':
        return 'assets/Images/revo.png';
      case 'bike':
      case 'motorcycle':
        return 'assets/icons/vehicles/bike.png';
      case 'truck':
        return 'assets/icons/vehicles/truck.png';
      case 'car':
      default:
        return 'assets/Images/car2.png';
    }
  }
}

/// Tap-map instructional banner + cancel/confirm bar. Public (not private
/// to custom_map.dart) so location_screen.dart can render it as the LAST
/// child of its outer Stack — on top of the floating action buttons and
/// app bar, instead of underneath them.
class TapMapOverlay extends StatelessWidget {
  const TapMapOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 40,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: AppColors.kBlack.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Tap a location or move the map to select a destination',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.kWhite,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        // Kept only as a visual hint for the old drag-to-center behavior.
        // IgnorePointer ensures it can never block a map tap.
        IgnorePointer(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Icon(
                Icons.location_pin,
                color: AppColors.kPrimary,
                size: 44,
              ),
            ),
          ),
        ),

        Positioned(
          bottom: 24,
          left: 20,
          right: 20,
          child: Row(
            children: [
              Expanded(
                child: _OverlayButton(
                  label: 'Cancel',
                  filled: false,

                  // Cancel now truly cancels; it no longer runs the
                  // confirm-and-continue logic.
                  onTap: () {
                    context
                        .read<LocationProvider>()
                        .exitTapMapSelectionMode();
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _OverlayButton(
                  label: 'Confirm',
                  filled: true,

                  // FIX: read the purpose + selected location and act on
                  // them (startRouteToPoint uses `context`) BEFORE exiting
                  // tap-map mode. exitTapMapSelectionMode() calls
                  // notifyListeners(), which the Selector<bool> in
                  // location_screen.dart is watching — that immediately
                  // tears this overlay (and this button's `context`) out
                  // of the tree. Calling startRouteToPoint(context, ...)
                  // AFTER that point used a dead context and threw,
                  // producing the blank white screen. Exiting tap-map mode
                  // is now the LAST thing this callback does.
                  onTap: () async {
                    final locationProvider =
                        context.read<LocationProvider>();

                    final purpose = locationProvider.tapMapPurpose;
                    final selectedLocation =
                        locationProvider.tapMapSelectedLocation;

                    if (selectedLocation == null) {
                      locationProvider.exitTapMapSelectionMode();
                      return;
                    }

                    if (purpose == TapMapPurpose.etaDestination) {
                      await locationProvider.startRouteToPoint(
                        context,
                        selectedLocation,
                      );
                    }

                    // NOTE:
                    // TapMapPurpose.shareLocation is no longer wired here.
                    // "Tap map" was removed from the Share Location sheet
                    // per the new ETA Destination button.

                    locationProvider.exitTapMapSelectionMode();
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final String label;
  final bool filled;
  final VoidCallback onTap;

  const _OverlayButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled
              ? AppColors.kPrimary
              : AppColors.kWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: filled
                ? AppColors.kPrimary
                : AppColors.kLighterGreyBorderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: filled
                ? AppColors.kWhite
                : AppColors.kSubtitleColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}