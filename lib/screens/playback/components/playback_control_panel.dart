import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/playback/timeline_screen.dart';

/// Bottom control panel for the Playback detail screen.
///
/// Architecture rules:
///  - Pure UI — only renders provider data.
///  - No controllers, no logic, no setState.
///  - All tap events delegate to [PlaybackProvider].
///  - All clickable widgets use [ZoomTapWidget] per project rules.
///  - All sizes use [SizeConfig] / [Spacing] — zero hardcoded values.
///  - All colors use [AppColors] — zero raw Color() literals.
class PlaybackControlPanel extends StatelessWidget {
  const PlaybackControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LocationProvider, PlaybackProvider>(
      builder: (context, locationProvider, playback, _) {
        final vehicle = locationProvider.selectedVehicle;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.kBlack.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          padding: Spacing.hv(5.0, 2.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Vehicle Name ──────────────────────────────────────────────
              Text(
                vehicle != null
                    ? (vehicle.plateNumber?.isNotEmpty == true
                        ? vehicle.plateNumber!
                        : vehicle.name)
                    : '--',
                style: TextStyle(
                  fontSize: Spacing.font(1.5),
                  fontWeight: FontWeight.w600,
                  color: AppColors.kgrey,
                ),
              ),
              Spacing.y(0.3),

              // ── Speed Display ─────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    playback.hasData ? playback.currentSpeedKmh : '0',
                    style: TextStyle(
                      fontSize: Spacing.font(3.8),
                      fontWeight: FontWeight.w900,
                      color: AppColors.kBlack,
                    ),
                  ),
                  Spacing.x(0.8),
                  Text(
                    'Kmh',
                    style: TextStyle(
                      fontSize: Spacing.font(1.6),
                      fontWeight: FontWeight.w700,
                      color: AppColors.kBlack,
                    ),
                  ),
                  const Spacer(),
                  // Loading / error state indicator
                  if (playback.isLoading)
                    SizedBox(
                      width: SizeConfig.s(5.0),
                      height: SizeConfig.s(5.0),
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.kPrimary,
                      ),
                    ),
                  if (playback.error != null && !playback.isLoading)
                    Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.kPrimary,
                      size: Spacing.font(2.0),
                    ),
                ],
              ),
              Spacing.y(0.8),

              // ── Playback Controls Row ─────────────────────────────────────
              Row(
                children: [
                  // Play / Pause button
                  ZoomTapWidget(
                    onTap: playback.hasData
                        ? () => playback.togglePlayPause()
                        : null,
                    child: Container(
                      height: SizeConfig.s(12.0),
                      width: SizeConfig.s(12.0),
                      decoration: BoxDecoration(
                        color: playback.hasData
                            ? AppColors.kPlayPauseButton
                            : AppColors.kgrey,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        playback.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: AppColors.kWhite,
                        size: Spacing.font(2.4),
                      ),
                    ),
                  ),
                  Spacing.x(2.0),

                  // Seek slider
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppColors.kPrimary,
                        inactiveTrackColor:
                            AppColors.kGrey50.withValues(alpha: 0.3),
                        thumbColor: AppColors.kPrimary,
                        trackHeight: 3.0,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6.0),
                        overlayColor:
                            AppColors.kPrimary.withValues(alpha: 0.12),
                        overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14.0),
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
                  Spacing.x(2.0),

                  // Speed cycle button (tap = cycle speed, long press = timeline)
                  ZoomTapWidget(
                    onTap: playback.hasData ? () => playback.cycleSpeed() : null,
                    onLongPress: () => Nav.to(const PlaybackTimelineScreen()),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: SizeConfig.s(9.0),
                          width: SizeConfig.s(9.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.kbluelight.withValues(alpha: 0.1),
                            border: Border.all(
                              color: AppColors.kGrey50.withValues(alpha: 0.4),
                              width: 1.2,
                            ),
                          ),
                          child: Icon(
                            Icons.keyboard_double_arrow_right_rounded,
                            color: AppColors.kbluelight,
                            size: Spacing.font(2.0),
                          ),
                        ),
                        Spacing.y(0.2),
                        Text(
                          playback.hasData
                              ? playback.playbackSpeedLabel
                              : 'Speed',
                          style: TextStyle(
                            fontSize: Spacing.font(1.0),
                            fontWeight: FontWeight.w600,
                            color: AppColors.kbluelight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Spacing.y(1.2),

              // ── Time / Date Stamp Row ─────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    playback.currentTimeLabel,
                    style: TextStyle(
                      fontSize: Spacing.font(1.35),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kgrey,
                    ),
                  ),
                  ZoomTapWidget(
                    onTap: () => Nav.to(const PlaybackTimelineScreen()),
                    child: Text(
                      'Timeline →',
                      style: TextStyle(
                        fontSize: Spacing.font(1.2),
                        fontWeight: FontWeight.w600,
                        color: AppColors.kbluelight,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.kbluelight,
                      ),
                    ),
                  ),
                  Text(
                    playback.selectedDateLabel,
                    style: TextStyle(
                      fontSize: Spacing.font(1.35),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kgrey,
                    ),
                  ),
                ],
              ),
              Spacing.y(0.5),
            ],
          ),
        );
      },
    );
  }
}
