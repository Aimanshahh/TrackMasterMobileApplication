import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/providers/alerts_management_provider.dart';

class AlertsStats extends StatelessWidget {
  final AlertsManagementProvider provider;

  const AlertsStats({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.kLightGreyBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: _buildStatColumn(
              count: provider.activeAlertsCount.toString(),
              label: 'alerts.active_rules'.tr(),
              color: AppColors.skyBlueColor,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.kLightGreyBorder,
          ),
          Expanded(
            child: _buildStatColumn(
              count: provider.inactiveAlertsCount.toString(),
              label: 'alerts.inactive'.tr(),
              color: AppColors.kgrey,
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.kLightGreyBorder,
          ),
          Expanded(
            child: _buildStatColumn(
              count: provider.alertTypesCount.toString(),
              label: 'alerts.types'.tr(),
              color: AppColors.korangelight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn({
    required String count,
    required String label,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
            fontFamily: 'Mulish',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.kgreydark,
            letterSpacing: 0.8,
            fontFamily: 'Mulish',
          ),
        ),
      ],
    );
  }
}
