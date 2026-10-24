import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/screens/playback/components/playback_control_panel.dart';
import 'package:track_master/screens/playback/components/timeline_card.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class PlaybackTimelineScreen extends StatelessWidget {
  const PlaybackTimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: Consumer<PlaybackProvider>(
        builder: (context, playback, _) {
          return SafeArea(
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding: Spacing.hv(5.0, 1.2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ZoomTapWidget(
                        onTap: () => Nav.back(),
                        child: Container(
                          height: SizeConfig.s(10.5),
                          width: SizeConfig.s(10.5),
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
                              Icons.arrow_back_ios_new_rounded,
                              color: AppColors.kBlack,
                              size: Spacing.font(2.0),
                            ),
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            'Play Back',
                            style: TextStyle(
                              color: AppColors.kBlack,
                              fontSize: Spacing.font(2.4),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            playback.selectedDateLabel,
                            style: TextStyle(
                              color: AppColors.kgrey,
                              fontSize: Spacing.font(1.2),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: SizeConfig.s(10.5)),
                    ],
                  ),
                ),

                // Embedded Control Panel
                const PlaybackControlPanel(),

                Spacing.y(1.5),

                // Body: loading / empty / list
                Expanded(
                  child: playback.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.kPrimary,
                          ),
                        )
                      : playback.routeData.segments.isEmpty
                          ? _buildEmpty(playback)
                          : ListView.builder(
                              padding: Spacing.only(bottom: 3.0),
                              itemCount: playback.routeData.segments.length,
                              itemBuilder: (context, index) {
                                final segments = playback.routeData.segments;
                                return TimelineCard(
                                  segment: segments[index],
                                  isFirst: index == 0,
                                  isLast: index == segments.length - 1,
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(PlaybackProvider playback) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            playback.error != null
                ? Icons.signal_wifi_off_rounded
                : Icons.route_rounded,
            size: 56,
            color: AppColors.kgrey,
          ),
          Spacing.y(2.0),
          Text(
            playback.error != null
                ? playback.error!
                : 'No timeline data for ${playback.selectedDateLabel}.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Spacing.font(1.6),
              color: AppColors.kgrey,
            ),
          ),
        ],
      ),
    );
  }
}
