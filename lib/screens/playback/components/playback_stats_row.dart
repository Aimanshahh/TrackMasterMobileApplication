import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/models/playback/playback_route_data.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class PlaybackStatsRow extends StatelessWidget {
  /// Pass [summary] from [PlaybackProvider.routeData.summary].
  /// Defaults to empty placeholders when null.
  final PlaybackSummary? summary;

  const PlaybackStatsRow({super.key, this.summary});

  @override
  Widget build(BuildContext context) {
    final PlaybackSummary s = summary ?? PlaybackSummary.empty;

    final List<Map<String, dynamic>> stats = [
      {
        'title': 'playback.length'.tr(),
        'value': s.totalDistance,
        'bgColor': const Color(0XFFD3E4F6),
        'textColor': const Color(0XFF1D487F),
      },
      {
        'title': 'playback.move_duration'.tr(),
        'value': s.moveDuration,
        'bgColor': const Color(0XFFCBE9CE),
        'textColor': const Color(0XFF1F5E24),
      },
      {
        'title': 'playback.stop_duration'.tr(),
        'value': s.stopDuration,
        'bgColor': const Color(0XFFD3E4F6),
        'textColor': const Color(0XFF1D487F),
      },
      {
        'title': 'playback.avg_speed'.tr(),
        'value': s.avgSpeed,
        'bgColor': const Color(0XFFF7D5D5),
        'textColor': const Color(0XFF8C1F1F),
      },
    ];

    return SizedBox(
      height: SizeConfig.h(7.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: Spacing.h(4.0),
        itemCount: stats.length,
        itemBuilder: (context, index) {
          final item = stats[index];
          return Container(
            margin: Spacing.h(1.0),
            padding: Spacing.hv(3.0, 1.0),
            decoration: BoxDecoration(
              color: item['bgColor'],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  item['title'],
                  style: TextStyle(
                    fontSize: Spacing.font(1.25),
                    color: (item['textColor'] as Color).withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacing.y(0.15),
                Text(
                  item['value'],
                  style: TextStyle(
                    fontSize: Spacing.font(1.35),
                    color: item['textColor'],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
