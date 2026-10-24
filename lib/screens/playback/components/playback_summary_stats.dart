import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/spacing.dart';

/// "Total Travel: 298.77 Km   Maximum Speed: 91 kph" row as shown in
/// the design image, with a subtle divider between them.
///
/// Architecture: pure UI — reads Provider, no logic, no setState.
class PlaybackSummaryStats extends StatelessWidget {
  const PlaybackSummaryStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<PlaybackProvider, (double, double)>(
      selector: (_, p) => (p.totalDistanceKm, p.maxSpeedKmh),
      builder: (context, data, _) {
        final totalKm = data.$1;
        final maxKph = data.$2;

        return Row(
          children: [
            // ── Total Travel ────────────────────────────────────────
            Expanded(
              child: _StatItem(
                label: 'playback.total_travel'.tr(),
                value:
                    '${totalKm.toStringAsFixed(2)} Km',
              ),
            ),

            // ── Divider ─────────────────────────────────────────────
            Container(
              width: 1.2,
              height: Spacing.font(3.5),
              color: AppColors.kGrey50.withValues(alpha: 0.4),
            ),

            // ── Maximum Speed ───────────────────────────────────────
            Expanded(
              child: _StatItem(
                label: 'playback.maximum_speed'.tr(),
                value: '${maxKph.toStringAsFixed(0)} kph',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.h(3.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontSize: Spacing.font(1.3),
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
            ),
          ),
          Spacing.y(0.2),
          Text(
            value,
            style: TextStyle(
              fontSize: Spacing.font(1.25),
              color: AppColors.kSubtitleColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
