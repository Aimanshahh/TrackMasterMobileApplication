import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Compact controls row: red circular play/pause button + seek slider +
/// speed badge (e.g. "2x"), exactly as shown in the design image.
///
/// Architecture: pure UI — reads Provider, no logic, no setState.
class PlaybackControlsRow extends StatelessWidget {
  const PlaybackControlsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaybackProvider>(
      builder: (context, playback, _) {
        return Row(
          children: [
            // ── Play / Pause circular button ─────────────────────
            ZoomTapWidget(
              onTap: playback.hasData ? () => playback.togglePlayPause() : null,
              child: Container(
                height: SizeConfig.s(11.0),
                width: SizeConfig.s(11.0),
                decoration: BoxDecoration(
                  color: playback.hasData
                      ? AppColors.kPrimary
                      : AppColors.kGrey50,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kPrimary.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    playback.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: AppColors.kWhite,
                    size: Spacing.font(2.6),
                  ),
                ),
              ),
            ),
            Spacing.x(2.0),

            // ── Seek slider ──────────────────────────────────────
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.kPrimary,
                  inactiveTrackColor: AppColors.kGrey50.withValues(alpha: 0.3),
                  thumbColor: AppColors.kPrimary,
                  trackHeight: 3.5,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7.0),
                  overlayColor: AppColors.kPrimary.withValues(alpha: 0.12),
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 16.0),
                ),
                child: Slider(
                  value: playback.currentFraction,
                  onChanged: playback.hasData
                      ? (v) {
                          if (playback.isPlaying) playback.pause();
                          playback.seek(v);
                        }
                      : null,
                  onChangeEnd: (v) => playback.seek(v),
                ),
              ),
            ),
            Spacing.x(1.5),

            // ── Speed badge ──────────────────────────────────────
            ZoomTapWidget(
              onTap: playback.hasData ? () => playback.cycleSpeed() : null,
              child: Container(
                padding: Spacing.hv(2.5, 1.0),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.kGrey50.withValues(alpha: 0.4),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kBlack.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  playback.hasData ? playback.playbackSpeedLabel : '1×',
                  style: TextStyle(
                    fontSize: Spacing.font(1.4),
                    fontWeight: FontWeight.bold,
                    color: AppColors.kBlack,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
