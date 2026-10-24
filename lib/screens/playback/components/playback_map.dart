import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/playback_provider.dart';

/// Playback map widget.
///
/// Architecture matches CustomMap (live screen) exactly:
///  - StatefulWidget so dispose() can null mapController, preventing the
///    "controller used after dispose" crash when navigating away.
///  - GoogleMap is created ONCE; only its `markers:` prop changes at ~30 fps
///    via ValueListenableBuilder<Set<Marker>> — zero widget-tree rebuilds.
///  - Polyline is read via context.select so it only triggers a rebuild when
///    the route actually changes (not every tick).
///  - North-up (bearing=0, tilt=0): the marker's rotation property shows
///    vehicle heading — rotating the camera causes jitter (same as live screen).
class PlaybackMap extends StatefulWidget {
  const PlaybackMap({super.key});

  @override
  State<PlaybackMap> createState() => _PlaybackMapState();
}

class _PlaybackMapState extends State<PlaybackMap> {
  PlaybackProvider? _provider;
  CameraPosition? _initialPosition;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _provider = Provider.of<PlaybackProvider>(context, listen: false);
  }

  @override
  void dispose() {
    // Null out the controller reference so any in-flight animateCamera calls
    // after this widget is gone are silently ignored (null-check in provider).
    _provider?.mapController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PlaybackProvider>();

    // Initial camera is set once — same pattern as CustomMap (live screen).
    if (_initialPosition == null) {
      final polyline = provider.polylinePoints;
      _initialPosition = CameraPosition(
        target: polyline.isNotEmpty
            ? polyline.first
            : const LatLng(33.6844, 73.0479),
        zoom: polyline.isNotEmpty ? 17.2 : 12,
        bearing: 0.0,
        tilt: 0.0,
      );
    }

    // Polyline only changes when a new route loads — Selector avoids per-tick rebuilds.
    final polyline = context.select<PlaybackProvider, List<LatLng>>(
      (p) => p.polylinePoints,
    );

    // Markers update at ~30 fps via ValueListenableBuilder — no widget rebuild needed.
    return ValueListenableBuilder<Set<Marker>>(
      valueListenable: provider.markerListenable,
      builder: (context, markers, _) {
        return Listener(
          onPointerDown: (_) {
            if (provider.isFollowing) provider.setFollowing(false);
          },
          child: GoogleMap(
            initialCameraPosition: _initialPosition!,
            onMapCreated: provider.setMapController,
            markers: markers,
            polylines: {
              if (polyline.length >= 2)
                Polyline(
                  polylineId: const PolylineId('route'),
                  points: polyline,
                  color: AppColors.kPrimary,
                  width: 4,
                ),
            },
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            // North-up: disabled so the car icon's rotation shows heading,
            // matching the live screen behaviour exactly.
            rotateGesturesEnabled: false,
            tiltGesturesEnabled: false,
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
          ),
        );
      },
    );
  }
}
