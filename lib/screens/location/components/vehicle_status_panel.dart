import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/vehicle_status.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/share_location_provider.dart';
import 'package:track_master/screens/location/components/battery_connect_status.dart';
import 'package:track_master/screens/location/components/travel_summary_section.dart';
import 'package:track_master/screens/location/components/vehicle_action_button.dart';
import 'package:track_master/screens/location/components/vehicle_icon_option.dart';
import 'package:track_master/screens/location/components/vehicle_stat_column.dart';
import 'package:track_master/screens/map_screen/components/share_location_bottom_sheet.dart';
import 'package:track_master/screens/playback/screen.dart';
import 'package:track_master/screens/send_command/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// The draggable bottom sheet shown on the Live Map screen.
/// Renders the selected vehicle's status, travel summary, and action buttons.
///
/// All display values are read directly from [LocationProvider] getters.
/// Zero business logic lives in this widget.
class VehicleStatusPanel extends StatelessWidget {
  const VehicleStatusPanel({super.key});

  String _translateStatus(String label) {
    if (label == 'Moving') return 'vehicles.moving'.tr();
    if (label == 'Idle') return 'vehicles.idle'.tr();
    if (label == 'Stopped') return 'vehicles.stopped'.tr();
    return 'vehicles.offline'.tr();
  }

  String _translateAcc(String acc) {
    if (acc == 'On') return 'vehicles.on'.tr();
    if (acc == 'Off') return 'vehicles.off'.tr();
    return acc;
  }

  // ── Dialog / Sheet helpers (UI orchestration only — no logic) ───────────────

  void _openShareSheet(BuildContext context, int? deviceId) {
    final shareProvider = context.read<ShareLocationProvider>();
    shareProvider.selectDeviceId(deviceId);
    shareProvider.resetState();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.kTransparent,
      builder: (_) => const ShareLocationBottomSheet(),
    );
  }

  void _openIconDialog(BuildContext context, LocationProvider provider) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.kWhite,
        shape: RoundedRectangleBorder(borderRadius: Spacing.radius(4.0)),
        child: Padding(
          padding: Spacing.all(5.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'location.change_icon'.tr(),
                style: TextStyle(
                  color: AppColors.kdimblueColor,
                  fontSize: Spacing.font(2.2),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacing.y(2.0),
              const Divider(
                height: 1,
                color: AppColors.kLighterGreyBorderColor,
              ),
              Spacing.y(1.5),
              VehicleIconOption(
                provider: provider,
                displayName: 'location.default_icon'.tr(),
                iconType: 'car',
                assetPath: 'assets/Images/car2.png',
              ),
              VehicleIconOption(
                provider: provider,
                displayName: 'location.premium_car'.tr(),
                iconType: 'revo',
                assetPath: 'assets/Images/revo.png',
              ),
              VehicleIconOption(
                provider: provider,
                displayName: 'vehicles.bike'.tr(),
                iconType: 'bike',
                assetPath: 'assets/icons/vehicles/bike.png',
              ),
              VehicleIconOption(
                provider: provider,
                displayName: 'vehicles.truck'.tr(),
                iconType: 'truck',
                assetPath: 'assets/icons/vehicles/truck.png',
              ),
              VehicleIconOption(
                provider: provider,
                displayName: 'location.arrow'.tr(),
                iconType: 'arrow',
                assetPath: 'assets/icons/bottom/arrow.png',
              ),
              Spacing.y(2.0),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: Nav.back,
                  child: Text(
                    'vehicles.cancel'.tr(),
                    style: const TextStyle(
                      color: AppColors.kgrey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, provider, _) {
final vehicle = provider.selectedVehicle;
if (vehicle == null || provider.isFleetFilterMode) return const SizedBox.shrink(); // CHANGED

        final double bottomPad = MediaQuery.of(context).padding.bottom;

        return DraggableScrollableSheet(
          initialChildSize: 0.35,
          minChildSize: 0.15,
          maxChildSize: 0.85,
          snap: true,
          snapSizes: const [0.35, 0.85],
          builder: (_, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: AppColors.kWhite,
                borderRadius: Spacing.radiusOnly(topLeft: 6.0, topRight: 6.0),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.kBlack.withValues(alpha: 0.12),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                controller: scrollController,
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: Spacing.hv(4.0, 1.2).copyWith(
                    bottom: Spacing.hv(4.0, 1.2).bottom + bottomPad,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Drag Handle ─────────────────────────────────────────
                      Center(
                        child: Container(
                          width: SizeConfig.w(10.0),
                          height: SizeConfig.h(0.5),
                          decoration: BoxDecoration(
                            color: AppColors.kgrey.withValues(alpha: 0.5),
                            borderRadius: Spacing.radius(3.0),
                          ),
                        ),
                      ),
                      Spacing.y(1.0),

                      // ── Plate + Speed Badge ──────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            provider.panelDisplayName,
                            style: TextStyle(
                              fontSize: Spacing.font(2.4),
                              fontWeight: FontWeight.bold,
                              color: AppColors.kBlack,
                            ),
                          ),
                          Container(
                            padding: Spacing.hv(3.0, 0.8),
                            decoration: BoxDecoration(
                              color: vehicle.status == VehicleStatus.running
                                  ? AppColors.klightGreenColor
                                      .withValues(alpha: 0.15)
                                  : AppColors.kbluelight
                                      .withValues(alpha: 0.15),
                              borderRadius: Spacing.radius(5.0),
                            ),
                            child: Text(
                              'location.speed_label'.tr(args: [vehicle.speedDisplay]),
                              style: TextStyle(
                                fontSize: Spacing.font(1.35),
                                color: vehicle.status == VehicleStatus.running
                                    ? AppColors.klightGreenColor
                                    : AppColors.kbluelight,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Spacing.y(0.8),

                      // ── Active Route / ETA Banner ────────────────────────────
                      // NEW — moved here from the floating top-of-screen card,
                      // which visually collided with the app bar. Only a
                      // Selector-driven rebuild of this small section, not
                      // the whole sheet, so it's cheap on every route update.
                      Selector<LocationProvider,
                          ({
                            bool isActive,
                            String? distance,
                            String? duration,
                            bool isFetching,
                            String? error,
                          })>(
                        selector: (_, p) => (
                          isActive: p.isRouteActive,
                          distance: p.routeDistanceText,
                          duration: p.routeDurationText,
                          isFetching: p.isFetchingRoute,
                          error: p.routeError,
                        ),
                        builder: (context, route, _) {
                          if (!route.isActive) return const SizedBox.shrink();
                          return Padding(
                            padding: EdgeInsets.only(bottom: SizeConfig.h(0.8)),
                            child: _RouteEtaBanner(
                              distance: route.distance,
                              duration: route.duration,
                              isFetching: route.isFetching,
                              error: route.error,
                              onStop: () => context
                                  .read<LocationProvider>()
                                  .stopPhoneToVehicleRoute(),
                            ),
                          );
                        },
                      ),

                      // ── Address ──────────────────────────────────────────────
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            color: AppColors.kgrey,
                            size: Spacing.font(2.0),
                          ),
                          Spacing.x(2.0),
                          Expanded(
                            child: Text(
                              vehicle.displayAddress,
                              style: TextStyle(
                                color: AppColors.kSubtitleColor,
                                fontWeight: FontWeight.w500,
                                fontSize: Spacing.font(1.4),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Spacing.y(1.0),

                      // ── Stats Row 1 ──────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          VehicleStatColumn(
                            label: _translateStatus(provider.panelStatusLabel),
                            value: provider.panelStatusValue,
                            isGreen: vehicle.status == VehicleStatus.running,
                          ),
                          VehicleStatColumn(
                            label: 'location.acc'.tr(),
                            value: _translateAcc(provider.panelAccStatus),
                          ),
                          VehicleStatColumn(
                            label: 'location.battery'.tr(),
                            value: provider.panelBatteryText,
                          ),
                          VehicleStatColumn(
                            label: 'location.expiry'.tr(),
                            value: provider.panelExpirationText,
                            textColor: (vehicle.remainingDays != null &&
                                    vehicle.remainingDays! <= 10)
                                ? AppColors.kRed
                                : (vehicle.remainingDays != null &&
                                        vehicle.remainingDays! <= 30)
                                    ? AppColors.korangelight
                                    : AppColors.klightGreenColor,
                          ),
                        ],
                      ),
                      Spacing.y(0.8),

                      // ── Battery Pill ─────────────────────────────────────────
                      BatteryConnectStatus(
                        batteryPercentage: provider.panelBatteryVal,
                        isConnected: provider.panelIsBatteryConnected,
                      ),
                      Spacing.y(0.8),

                      // ── Stats Row 2 ──────────────────────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: VehicleStatColumn(
                              label: 'location.today_mileage'.tr(),
                              value: provider.panelTodayMileageText,
                            ),
                          ),
                          Expanded(
                            child: VehicleStatColumn(
                              label: 'location.total_mileage'.tr(),
                              value: provider.panelTotalMileageText,
                            ),
                          ),
                        ],
                      ),
                      Spacing.y(2.0),

                      // ── Travel Summary ───────────────────────────────────────
                      const TravelSummarySection(),
                      Spacing.y(2),

                      // ── Action Buttons ───────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          VehicleActionButton(
                            icon: Icons.play_arrow_rounded,
                            color: AppColors.kbluelight,
                            label: 'location.playback'.tr(),
                            onTap: () => Nav.to(const PlaybackScreen()),
                          ),
                          VehicleActionButton(
                            icon: Icons.directions_car_rounded,
                            color: AppColors.korangelight,
                            label: 'location.icon'.tr(),
                            onTap: () => _openIconDialog(context, provider),
                          ),
                          VehicleActionButton(
                            icon: vehicle.isLocked
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            color: vehicle.isLocked
                                ? AppColors.kRed
                                : AppColors.klightGreenColor,
                            label: vehicle.isLocked ? 'location.unlock'.tr() : 'location.lock'.tr(),
                            onTap: () => Nav.to(const SendCommandScreen()),
                          ),
                          VehicleActionButton(
                            icon: Icons.share_rounded,
                            color: AppColors.kPrimary,
                            label: 'location.share'.tr(),
                            onTap: () => _openShareSheet(context, vehicle.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Compact distance/duration display for an active route, embedded in the
/// vehicle status sheet. Replaces the old floating card that used to sit
/// at the top of the screen (which overlapped the app bar).
class _RouteEtaBanner extends StatelessWidget {
  const _RouteEtaBanner({
    required this.distance,
    required this.duration,
    required this.isFetching,
    required this.error,
    required this.onStop,
  });

  final String? distance;
  final String? duration;
  final bool isFetching;
  final String? error;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final bool hasError = error != null;

    return Container(
      width: double.infinity,
      padding: Spacing.hv(3.0, 1.2),
      decoration: BoxDecoration(
        color: hasError
            ? AppColors.kRed.withValues(alpha: 0.08)
            : AppColors.kPrimary.withValues(alpha: 0.08),
        borderRadius: Spacing.radius(3.0),
        border: Border.all(
          color: hasError
              ? AppColors.kRed.withValues(alpha: 0.3)
              : AppColors.kPrimary.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasError ? Icons.error_outline : Icons.alt_route_rounded,
            color: hasError ? AppColors.kRed : AppColors.kPrimary,
            size: Spacing.font(2.0),
          ),
          Spacing.x(2.0),
          Expanded(
            child: hasError
                ? Text(
                    error!,
                    style: TextStyle(
                      fontSize: Spacing.font(1.3),
                      fontWeight: FontWeight.w600,
                      color: AppColors.kRed,
                    ),
                  )
                : (isFetching && distance == null)
                    ? Text(
                        'Calculating route…',
                        style: TextStyle(
                          fontSize: Spacing.font(1.35),
                          fontWeight: FontWeight.w600,
                          color: AppColors.kSubtitleColor,
                        ),
                      )
                    : Row(
                        children: [
                          Text(
                            distance ?? '--',
                            style: TextStyle(
                              fontSize: Spacing.font(1.5),
                              fontWeight: FontWeight.bold,
                              color: AppColors.kBlack,
                            ),
                          ),
                          Spacing.x(2.0),
                          Text(
                            '•',
                            style: TextStyle(color: AppColors.kSubtitleColor),
                          ),
                          Spacing.x(2.0),
                          Text(
                            duration ?? '--',
                            style: TextStyle(
                              fontSize: Spacing.font(1.5),
                              fontWeight: FontWeight.bold,
                              color: AppColors.kPrimary,
                            ),
                          ),
                        ],
                      ),
          ),
          GestureDetector(
            onTap: onStop,
            child: Icon(
              Icons.close_rounded,
              color: AppColors.kSubtitleColor,
              size: Spacing.font(2.0),
            ),
          ),
        ],
      ),
    );
  }
}