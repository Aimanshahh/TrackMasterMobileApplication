import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/constants/app_formatter.dart';
import 'package:track_master/models/playback/playback_segment.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// "Last Trip" section matching the design image:
///   - Bold "Last Trip" label in a red pill
///   - Start / End timestamps + addresses
///   - Car image on the left, stats on the right:
///       Distance, Max Speed, Duration, Date/Time, Idle
///
/// Architecture: pure UI — reads Provider, no logic, no setState.
class PlaybackLastTrip extends StatelessWidget {
  const PlaybackLastTrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaybackProvider>(
      builder: (context, playback, _) {
        final PlaybackSegment? trip = playback.lastTripSegment;
        if (trip == null) return const SizedBox.shrink();

        final String startTime = _formatDateTime(trip.startTime);
        final String endTime = _formatDateTime(trip.endTime);
        final String startAddress =
            trip.address.isNotEmpty ? trip.address : '--';
        // End address: try to find from next segment
        final segs = playback.routeData.segments;
        String endAddress = '--';
        final int tripIdx = segs.indexOf(trip);
        if (tripIdx >= 0 && tripIdx + 1 < segs.length) {
          endAddress = segs[tripIdx + 1].address.isNotEmpty
              ? segs[tripIdx + 1].address
              : '--';
        }

        final String distance = trip.distance;
        final String maxSpeed = '${trip.topSpeed.toStringAsFixed(0)} kph';
        final String duration = trip.duration;
        final String date = _formatDateTime(trip.startTime);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── "Last Trip" header pill ──────────────────────────────────
            Center(
              child: Container(
                padding: Spacing.hv(6.0, 1.0),
                decoration: BoxDecoration(
                  color: AppColors.kPrimary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  'playback.last_trip'.tr(),
                  style: TextStyle(
                    fontSize: Spacing.font(1.5),
                    fontWeight: FontWeight.bold,
                    color: AppColors.kWhite,
                  ),
                ),
              ),
            ),
            Spacing.y(2.0),

            // ── Start / End rows ─────────────────────────────────────────
            _AddressRow(
              label: '${'playback.start'.tr()} :',
              time: startTime,
              address: startAddress,
              icon: Icons.location_on_rounded,
            ),
            Spacing.y(0.8),
            _AddressRow(
              label: '${'playback.end'.tr()} :',
              time: endTime,
              address: endAddress,
              icon: Icons.location_on_rounded,
            ),
            Spacing.y(2.0),

            // ── Car image + stats row ────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Car image
                Image.asset(
                  'assets/Images/6.png',
                  width: SizeConfig.w(28.0),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.directions_car_rounded,
                    size: SizeConfig.w(22.0),
                    color: AppColors.kPrimary,
                  ),
                ),
                Spacing.x(3.0),

                // Stats column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatRow(
                        icon: Icons.route_rounded,
                        label: '${'playback.distance'.tr()}: $distance',
                      ),
                      Spacing.y(0.8),
                      _StatRow(
                        icon: Icons.speed_rounded,
                        label: '${'playback.max_speed'.tr()}: $maxSpeed',
                      ),
                      Spacing.y(0.8),
                      _StatRow(
                        icon: Icons.timer_rounded,
                        label: duration,
                      ),
                      Spacing.y(0.8),
                      _StatRow(
                        icon: Icons.calendar_month_rounded,
                        label: date,
                      ),
                      Spacing.y(0.8),
                      _StatRow(
                        icon: Icons.pause_circle_rounded,
                        label: duration,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  static String _formatDateTime(String raw) {
    if (raw.isEmpty) return '--';
    try {
      final dt = AppFormatter.parseUtcToLocal(raw);
      if (dt == null) return '--';
      final d = dt.day.toString().padLeft(2, '0');
      final mo = dt.month.toString().padLeft(2, '0');
      final y = dt.year.toString();
      final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final mi = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour >= 12 ? 'pm' : 'am';
      return '$d/$mo/$y $h:$mi $period';
    } catch (_) {
      return raw.length > 16 ? raw.substring(0, 16) : raw;
    }
  }
}

/// Single address line: "Start : <time>    <icon> <address>"
class _AddressRow extends StatelessWidget {
  final String label;
  final String time;
  final String address;
  final IconData icon;

  const _AddressRow({
    required this.label,
    required this.time,
    required this.address,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label + time
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: Spacing.font(1.2),
                fontWeight: FontWeight.bold,
                color: AppColors.kPrimary,
              ),
            ),
            Text(
              time,
              style: TextStyle(
                fontSize: Spacing.font(1.15),
                color: AppColors.kBlack,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Spacing.x(3.0),

        // Icon + address
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: AppColors.kPrimary,
                size: Spacing.font(1.6),
              ),
              Spacing.x(1.0),
              Expanded(
                child: Text(
                  address,
                  style: TextStyle(
                    fontSize: Spacing.font(1.15),
                    color: AppColors.kSubtitleColor,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Single stat line with icon + label.
class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: AppColors.kPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColors.kWhite,
            size: Spacing.font(1.4),
          ),
        ),
        Spacing.x(2.0),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: Spacing.font(1.25),
              color: AppColors.kBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
