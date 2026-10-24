import 'package:flutter/material.dart';
import 'package:track_master/providers/commands_provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class CommandHistoryCard extends StatelessWidget {
  final CommandItem item;

  const CommandHistoryCard({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = item.isStop ? AppColors.kPrimary : AppColors.earnedPointsGreen;
    
    return Container(
      margin: Spacing.only(bottom: 1.5),
      padding: Spacing.all(3.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.03),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          // Circular power icon
          Container(
            width: SizeConfig.s(11.0),
            height: SizeConfig.s(11.0),
            decoration: BoxDecoration(
              color: AppColors.kLightGreyBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.power_settings_new_rounded,
                color: statusColor,
                size: Spacing.font(2.2),
              ),
            ),
          ),
          Spacing.x(3.5),
          // Command Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.status,
                style: TextStyle(
                  color: AppColors.kBlack,
                  fontSize: Spacing.font(1.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Spacing.y(0.4),
              Text(
                item.time,
                style: TextStyle(
                  color: AppColors.kgrey,
                  fontSize: Spacing.font(1.2),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
