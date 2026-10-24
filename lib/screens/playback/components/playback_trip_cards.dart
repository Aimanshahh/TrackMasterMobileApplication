import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Two progress-bar cards matching the design image:
///  - "Total Travel (Trips: 11)"  with elapsed time and a red progress bar
///  - "Stop hours (Stops: 12)"    with elapsed time and a red progress bar
///
/// Architecture: pure UI — reads Provider, no logic, no setState.
class PlaybackTripCards extends StatelessWidget {
  const PlaybackTripCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaybackProvider>(
      builder: (context, playback, _) {
        final totalKm = playback.totalDistanceKm;
        final maxKm = playback.maxTripDistanceKm;
        final int totalTrips = playback.totalTrips;

        final int totalStopSecs = playback.totalStopSeconds;
        final int maxStopSecs = playback.maxStopSeconds;
        final int totalStops = playback.totalStops;
        final String stopDuration = playback.totalStopDurationLabel;
        final String moveDuration = playback.routeData.summary.moveDuration;

        final double travelFraction =
            maxKm > 0 ? (totalKm / maxKm).clamp(0.0, 1.0) : 0.0;
        final double stopFraction = maxStopSecs > 0
            ? (totalStopSecs / maxStopSecs).clamp(0.0, 1.0)
            : 0.0;

        return Row(
          children: [
            // ── Total Travel card ────────────────────────────────────────
            Expanded(
              child: _TripProgressCard(
                title: '${'playback.total_travel'.tr()} (${'playback.trips_count'.tr()}: $totalTrips)',
                subtitle: moveDuration,
                fraction: travelFraction,
              ),
            ),
            Spacing.x(3.0),

            // ── Stop Hours card ──────────────────────────────────────────
            Expanded(
              child: _TripProgressCard(
                title: '${'playback.stop_hours'.tr()} (${'playback.stops'.tr()}: $totalStops)',
                subtitle: stopDuration,
                fraction: stopFraction,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Internal single card — NOT a reusable widget outside this screen.
class _TripProgressCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double fraction; // 0.0 – 1.0

  const _TripProgressCard({
    required this.title,
    required this.subtitle,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.hv(3.0, 2.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.kLighterGreyBorderColor,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Title ────────────────────────────────────────────────────
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: Spacing.font(1.2),
              fontWeight: FontWeight.w600,
              color: AppColors.kSubtitleColor,
            ),
          ),
          Spacing.y(1.2),

          // ── Progress bar ─────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: SizeConfig.h(0.8),
              backgroundColor: AppColors.kGrey50.withValues(alpha: 0.25),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.kPrimary),
            ),
          ),
          Spacing.y(1.0),

          // ── Subtitle (duration) ───────────────────────────────────────
          Text(
            subtitle,
            style: TextStyle(
              fontSize: Spacing.font(1.15),
              color: AppColors.kgrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
