import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/constants/app_formatter.dart';
import 'package:track_master/models/playback/playback_segment.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class TimelineCard extends StatelessWidget {
  final PlaybackSegment segment;
  final bool isFirst;
  final bool isLast;

  const TimelineCard({
    super.key,
    required this.segment,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isParking = segment.type == 'P';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left side: Timeline line and icon
          SizedBox(
            width: SizeConfig.w(15.0),
            child: Column(
              children: [
                // Top line segment
                Expanded(
                  child: Container(
                    width: 2.0,
                    color: isFirst
                        ? Colors.transparent
                        : AppColors.kLighterGreyBorderColor,
                  ),
                ),
                // Circle bubble
                Container(
                  height: SizeConfig.s(9.0),
                  width: SizeConfig.s(9.0),
                  decoration: BoxDecoration(
                    color: isParking
                        ? AppColors.kborderGrey
                        : AppColors.referEmailBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isParking
                        ? const Text(
                            'P',
                            style: TextStyle(
                              color: AppColors.kWhite,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          )
                        : Icon(
                            Icons.navigation_rounded,
                            color: AppColors.kWhite,
                            size: Spacing.font(1.5),
                          ),
                  ),
                ),
                // Bottom line segment
                Expanded(
                  child: Container(
                    width: 2.0,
                    color: isLast
                        ? Colors.transparent
                        : AppColors.kLighterGreyBorderColor,
                  ),
                ),
              ],
            ),
          ),

          // Right side: Detail card
          Expanded(
            child: Container(
              margin: Spacing.only(right: 4.0, top: 1.0, bottom: 1.0),
              padding: Spacing.all(2.5),
              decoration: BoxDecoration(
                color: AppColors.kLightRedBg.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Start time
                  Text(
                    _formatTime(segment.startTime),
                    style: TextStyle(
                      fontSize: Spacing.font(1.4),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kBlack,
                    ),
                  ),
                  Spacing.y(0.8),

                  if (isParking) ...[
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            color: AppColors.kborderGrey,
                            size: Spacing.font(1.4)),
                        Spacing.x(1.0),
                        Flexible(
                          child: Text(
                            segment.duration,
                            style: TextStyle(
                              fontSize: Spacing.font(1.2),
                              color: AppColors.kborderGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (segment.address.isNotEmpty) ...[
                      Spacing.y(0.8),
                      Text(
                        segment.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: Spacing.font(1.15),
                          color: AppColors.kgreydark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ] else ...[
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            color: AppColors.kborderGrey,
                            size: Spacing.font(1.4)),
                        Spacing.x(1.0),
                        Flexible(
                          child: Text(
                            segment.duration,
                            style: TextStyle(
                              fontSize: Spacing.font(1.2),
                              color: AppColors.kborderGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Spacing.x(2.0),
                        Icon(Icons.alt_route_rounded,
                            color: AppColors.kborderGrey,
                            size: Spacing.font(1.4)),
                        Spacing.x(1.0),
                        Flexible(
                          child: Text(
                            segment.distance,
                            style: TextStyle(
                              fontSize: Spacing.font(1.2),
                              color: AppColors.kborderGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Spacing.x(2.0),
                        Icon(Icons.speed_rounded,
                            color: AppColors.kborderGrey,
                            size: Spacing.font(1.4)),
                        Spacing.x(1.0),
                        Flexible(
                          child: Text(
                            segment.avgSpeed,
                            style: TextStyle(
                              fontSize: Spacing.font(1.2),
                              color: AppColors.kborderGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(String raw) {
    if (raw.isEmpty) return '--:--';
    try {
      final dt = AppFormatter.parseUtcToLocal(raw);
      if (dt == null) return '--:--';
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) {
      if (raw.length >= 5) return raw.substring(0, 5);
      return raw;
    }
  }
}
