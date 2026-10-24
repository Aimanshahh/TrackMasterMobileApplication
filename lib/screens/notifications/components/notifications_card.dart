import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/event_model.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/utils/time_ago_helper.dart';

class NotificationCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onDelete;

  const NotificationCard({
    super.key,
    required this.event,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String title = event.deviceName ?? 'Vehicle Alert';
    final String description = event.message ?? '';
    final String formattedTime = TimeAgoHelper.formatDecent(event.time ?? event.createdAt);

    final String msg = description.toLowerCase();
    final bool isPositive =
        msg.contains("ignition: on") || msg.contains("enter");

    return Container(
      margin: Spacing.hv(4.0, 0.6),
      padding: Spacing.all(4.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: Stack(
        children: [
          // Close button at top right
          Positioned(
            top: 0,
            right: 0,
            child: GestureDetector(
              onTap: onDelete,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.all(4.0),
                child: Icon(
                  Icons.close,
                  color: AppColors.kBlack,
                  size: 16,
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.only(
                right: 20.0), // give space for close button
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.center, // center items vertically
              children: [
                // Circular icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3F4F6), // light grey background
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.power_settings_new_rounded,
                      color: isPositive
                          ? const Color(0xFF00C853)
                          : const Color(0xFFEA3A3A),
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Text columns
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Spacing.y(.4),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
