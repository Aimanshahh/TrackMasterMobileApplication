import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as osm;

/// Wraps flutter_map's [MapController] with the small subset of animated
/// camera behavior LocationProvider relies on for GoogleMapController
/// (animateCamera / moveCamera / zoomTo / fit-bounds). This keeps all of
/// LocationProvider's existing follow/recenter/flatten logic reusable for
/// OSM with a parallel branch instead of a rewrite.
///
/// flutter_map has no built-in animated camera (unlike GoogleMap's
/// animateCamera), so short lat/lng/zoom tweens are driven manually here
/// with a plain [AnimationController] supplied by CustomMap's State
/// (via TickerProviderStateMixin).
class OsmCameraController {
  OsmCameraController(this._mapController, this._vsync);

  final MapController _mapController;
  final TickerProvider _vsync;
  AnimationController? _activeAnimation;

  double get currentZoom => _mapController.camera.zoom;
  osm.LatLng get currentCenter => _mapController.camera.center;

  /// Immediate, non-animated jump — used for high-frequency updates
  /// (e.g. per-animation-frame follow ticks) where a tween per frame would
  /// be wasted work.
  void moveImmediate(osm.LatLng target, double zoom) {
    _activeAnimation?.stop();
    _mapController.move(target, zoom);
  }

  /// Smooth camera move, mirroring GoogleMapController.animateCamera.
  Future<void> animateTo(
    osm.LatLng target,
    double zoom, {
    Duration duration = const Duration(milliseconds: 350),
  }) async {
    _activeAnimation?.dispose();

    final osm.LatLng startCenter = _mapController.camera.center;
    final double startZoom = _mapController.camera.zoom;

    final AnimationController controller = AnimationController(
      vsync: _vsync,
      duration: duration,
    );
    _activeAnimation = controller;

    final Animation<double> curved = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );
    final Tween<double> latTween =
        Tween(begin: startCenter.latitude, end: target.latitude);
    final Tween<double> lngTween =
        Tween(begin: startCenter.longitude, end: target.longitude);
    final Tween<double> zoomTween = Tween(begin: startZoom, end: zoom);

    void tick() {
      _mapController.move(
        osm.LatLng(latTween.evaluate(curved), lngTween.evaluate(curved)),
        zoomTween.evaluate(curved),
      );
    }

    controller.addListener(tick);
    try {
      await controller.forward();
    } finally {
      controller.removeListener(tick);
      controller.dispose();
      if (identical(_activeAnimation, controller)) {
        _activeAnimation = null;
      }
    }
  }

  /// Immediate bounds fit (used for the fleet-filter multi-vehicle view).
  /// Takes plain latlong2 corners so callers (LocationProvider) don't need
  /// to import flutter_map just to build a LatLngBounds. flutter_map
  /// doesn't offer a straightforward *animated* bounds fit, so this jumps
  /// directly — acceptable since it only runs on an explicit filter tap,
  /// not every animation frame.
  void fitBoundsFromCorners(
    osm.LatLng southwest,
    osm.LatLng northeast, {
    double paddingPx = 60.0,
  }) {
    _activeAnimation?.stop();
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(southwest, northeast),
        padding: EdgeInsets.all(paddingPx),
      ),
    );
  }

  void zoomTo(double zoom) {
    _activeAnimation?.stop();
    _mapController.move(_mapController.camera.center, zoom);
  }

  void dispose() {
    _activeAnimation?.dispose();
  }
}