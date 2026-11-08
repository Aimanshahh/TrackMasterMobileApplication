import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/spacing.dart';

/// Shows "Playing : 4/11/2023 12:45:10 PM" on the left and "Status : Stop" on
/// the right. The time follows the marker. While the vehicle is inside a stop,
/// a second line shows "Stopped 3:00 PM – 3:25 PM · 25min".
///
/// Architecture: pure UI — reads Provider, no logic, no setState.
class PlaybackPlayingHeader extends StatelessWidget {
  const PlaybackPlayingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<PlaybackProvider, (String, String, String?)>(
      selector: (_, p) =>
          (p.playingTimeLabel, p.currentStatusLabel, p.currentStopLabel),
      builder: (context, data, _) {
        final dateTimeLabel = data.$1;
        final statusLabel = data.$2;
        final String? stopLabel = data.$3;
        final bool isMoving = statusLabel == 'Moving';
        final String localizedStatus =
            isMoving ? 'playback.moving'.tr() : 'playback.stop'.tr();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ── Playing label ─────────────────────────────────────
                Flexible(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'playback.playing'.tr(),
                          style: TextStyle(
                            fontSize: Spacing.font(1.35),
                            fontWeight: FontWeight.bold,
                            color: AppColors.kPrimary,
                          ),
                        ),
                        TextSpan(
                          text: dateTimeLabel,
                          style: TextStyle(
                            fontSize: Spacing.font(1.35),
                            fontWeight: FontWeight.w600,
                            color: AppColors.kBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Spacing.x(2.0),

                // ── Status label ──────────────────────────────────────
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'playback.status'.tr(),
                        style: TextStyle(
                          fontSize: Spacing.font(1.35),
                          fontWeight: FontWeight.bold,
                          color: AppColors.kPrimary,
                        ),
                      ),
                      TextSpan(
                        text: localizedStatus,
                        style: TextStyle(
                          fontSize: Spacing.font(1.35),
                          fontWeight: FontWeight.bold,
                          color: isMoving
                              ? AppColors.klightGreenColor
                              : AppColors.kBlack,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ── Stop info (only while the vehicle is stopped) ─────────
            if (stopLabel != null) ...[
              Spacing.y(0.4),
              Text(
                stopLabel,
                style: TextStyle(
                  fontSize: Spacing.font(1.25),
                  fontWeight: FontWeight.w600,
                  color: AppColors.kPrimary,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}