import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/screens/playback/components/playback_address_row.dart';
import 'package:track_master/screens/playback/components/playback_controls_row.dart';
import 'package:track_master/screens/playback/components/playback_filter_pills.dart';
import 'package:track_master/screens/playback/components/playback_last_trip.dart';
import 'package:track_master/screens/playback/components/playback_map.dart';
import 'package:track_master/screens/playback/components/playback_playing_header.dart';
import 'package:track_master/screens/playback/components/playback_summary_stats.dart';
import 'package:track_master/screens/playback/components/playback_trip_cards.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Playback detail screen — matches the image design exactly.
///
/// Layout:
///   ┌──────────────────────────────────────┐
///   │  Map (top 42% of screen)             │
///   ├──────────────────────────────────────┤
///   │  Scrollable data panel (bottom 58%)  │
///   │    Playing header + Status           │
///   │    Address row                       │
///   │    Controls row (play/slider/speed)  │
///   │    Filter pills                      │
///   │    ── divider ──                     │
///   │    Summary stats                     │
///   │    Trip cards                        │
///   │    Last Trip section                 │
///   └──────────────────────────────────────┘
///
/// Architecture: pure UI — no setState, no controllers, no logic.
class PlaybackDetailScreen extends StatelessWidget {
  const PlaybackDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double screenHeight = SizeConfig.screenHeight;

    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: Consumer<PlaybackProvider>(
        builder: (context, playback, _) {
          return Column(
            children: [
              // ════════════════════════════════════════════════════
              // 1. MAP SECTION  (top ~42 %)
              // ════════════════════════════════════════════════════
              SizedBox(
                height: screenHeight * 0.42,
                child: Stack(
                  children: [
                    // Background map
                    const Positioned.fill(child: PlaybackMap()),

                    // Loading overlay
                    if (playback.isLoading)
                      Positioned.fill(
                        child: Container(
                          color: AppColors.kBlack.withValues(alpha: 0.15),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.kPrimary,
                            ),
                          ),
                        ),
                      ),

                    // AppBar row (back + title + calendar)
                    Positioned(
                      top: statusBarHeight + SizeConfig.h(1.0),
                      left: SizeConfig.w(4.0),
                      right: SizeConfig.w(4.0),
                      child: const _MapAppBar(),
                    ),

                    // No-data banner
                    if (!playback.isLoading && !playback.hasData)
                      Positioned(
                        bottom: SizeConfig.h(8.0),
                        left: SizeConfig.w(8.0),
                        right: SizeConfig.w(8.0),
                        child: Container(
                          padding: Spacing.hv(4.0, 2.0),
                          decoration: BoxDecoration(
                            color: AppColors.kWhite,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.kBlack.withValues(alpha: 0.08),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                playback.error != null
                                    ? Icons.wifi_off_rounded
                                    : Icons.route_rounded,
                                color: playback.error != null
                                    ? AppColors.kPrimary
                                    : AppColors.kgrey,
                                size: 20,
                              ),
                              Spacing.x(2.0),
                              Flexible(
                                child: Text(
                                  playback.error ??
                                      'No route data for this date.',
                                  style: TextStyle(
                                    fontSize: Spacing.font(1.4),
                                    color: AppColors.kBlack,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Zoom controls (right side)
                    Positioned(
                      right: SizeConfig.w(4.0),
                      bottom: SizeConfig.h(2.0),
                      child: Consumer<PlaybackProvider>(
                        builder: (_, pb, __) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _MapIconButton(
                              icon: Icons.add,
                              onTap: pb.zoomIn,
                            ),
                            Spacing.y(0.8),
                            _MapIconButton(
                              icon: Icons.remove,
                              onTap: pb.zoomOut,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Camera-follow button
                    if (playback.hasData)
                      Positioned(
                        right: SizeConfig.w(4.0),
                        bottom: SizeConfig.h(12.0),
                        child: _MapIconButton(
                          icon: playback.isFollowing
                              ? Icons.gps_fixed_rounded
                              : Icons.gps_not_fixed_rounded,
                          color: playback.isFollowing
                              ? AppColors.kPrimary
                              : AppColors.kBlack,
                          background: playback.isFollowing
                              ? AppColors.kPrimary
                              : AppColors.kWhite,
                          iconColor: playback.isFollowing
                              ? AppColors.kWhite
                              : AppColors.kBlack,
                          onTap: () {
                            playback.setFollowing(true);
                            playback.fitRouteCameraToCurrentPosition();
                          },
                        ),
                      ),
                  ],
                ),
              ),

              // ════════════════════════════════════════════════════
              // 2. DATA PANEL  (bottom ~58 %)
              // ════════════════════════════════════════════════════
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.kWhite,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(22),
                      topRight: Radius.circular(22),
                    ),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: Spacing.hv(5.0, 2.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Playing header ──────────────────────────────
                        const PlaybackPlayingHeader(),
                        Spacing.y(0.8),

                        // ── Address row ─────────────────────────────────
                        const PlaybackAddressRow(),
                        Spacing.y(1.5),

                        // ── Play controls row ───────────────────────────
                        const PlaybackControlsRow(),
                        Spacing.y(2.0),

                        // ── Date filter pills ───────────────────────────
                        const PlaybackFilterPills(),
                        Spacing.y(2.0),

                        // ── Thin divider ────────────────────────────────
                        Divider(
                          color: AppColors.kGrey50.withValues(alpha: 0.3),
                          thickness: 1.0,
                        ),
                        Spacing.y(1.5),

                        // ── Summary stats ───────────────────────────────
                        const PlaybackSummaryStats(),
                        Spacing.y(2.0),

                        // ── Trip progress cards ─────────────────────────
                        const PlaybackTripCards(),
                        Spacing.y(2.5),

                        // ── Last Trip section ───────────────────────────
                        const PlaybackLastTrip(),
                        Spacing.y(2.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Map AppBar ────────────────────────────────────────────────────────────

/// Top row on the map: back button (left), "Play Back" title (center), calendar
/// icon (right). Calendar opens the showCustomDateBottomSheet via provider.
class _MapAppBar extends StatelessWidget {
  const _MapAppBar();

  @override
  Widget build(BuildContext context) {
    return Consumer2<LocationProvider, PlaybackProvider>(
      builder: (context, locationProvider, playback, _) {
        final int? deviceId = locationProvider.selectedVehicle?.id;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back button
            ZoomTapWidget(
              onTap: () => Nav.back(),
              child: _AppBarIconButton(icon: Icons.arrow_back_ios_new_rounded),
            ),

            // Title
            Text(
              'Play Back',
              style: TextStyle(
                color: AppColors.kBlack,
                fontSize: Spacing.font(2.2),
                fontWeight: FontWeight.bold,
              ),
            ),

            // Calendar button
            ZoomTapWidget(
              onTap: () {
                if (deviceId != null) {
                  playback.showCustomDateBottomSheet(
                    context,
                    deviceId: deviceId,
                  );
                }
              },
              child: _AppBarIconButton(icon: Icons.calendar_month_rounded),
            ),
          ],
        );
      },
    );
  }
}

/// Circular white icon button used in the map appbar.
class _AppBarIconButton extends StatelessWidget {
  final IconData icon;

  const _AppBarIconButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.s(10.0),
      width: SizeConfig.s(10.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.12),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          color: AppColors.kBlack,
          size: Spacing.font(2.0),
        ),
      ),
    );
  }
}

/// Zoom / GPS-follow icon button on the map.
class _MapIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final Color? background;
  final Color? iconColor;

  const _MapIconButton({
    required this.icon,
    required this.onTap,
    this.color,
    this.background,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        height: SizeConfig.s(9.5),
        width: SizeConfig.s(9.5),
        decoration: BoxDecoration(
          color: background ?? AppColors.kWhite,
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
            color: iconColor ?? AppColors.kPrimary,
            size: Spacing.font(2.2),
          ),
        ),
      ),
    );
  }
}
