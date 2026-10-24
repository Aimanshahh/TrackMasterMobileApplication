import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/fuel_summary_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// Shows macro-level fleet analytics: total consumption, refuels, and thefts.
class FleetFuelHeaderCard extends StatelessWidget {
  const FleetFuelHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FuelSummaryProvider>(
      builder: (context, provider, child) {
        final totalFuel = provider.totalFuelConsumed.toStringAsFixed(1);
        final totalRefuels = provider.totalRefuels.toString();
        final totalThefts = provider.totalThefts.toString();

        return Container(
          margin: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(3.5),
            vertical: SizeConfig.h(0.8),
          ),
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
            boxShadow: [
              BoxShadow(
                color: AppColors.kBlack.withValues(alpha: 0.04),
                spreadRadius: 1,
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.w(4.0),
              vertical: SizeConfig.h(2.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextWidget(
                  text: "fuel_summary.fleet_analytics".tr(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kBlack,
                  ),
                ),
                SizedBox(height: SizeConfig.h(2.0)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMetricColumn(
                      icon: 'assets/icons/logos/fuel.png',
                      value: '$totalFuel ${'fuel_summary.liters'.tr()}',
                      label: 'fuel_summary.fuel_consumed'.tr(),
                      color: AppColors.korangelight,
                    ),
                    _buildDivider(),
                    _buildMetricColumn(
                      icon: 'assets/icons/logos/cash.png',
                      value: totalRefuels,
                      label: 'fuel_summary.refuels_detected'.tr(),
                      color: AppColors.klightGreenColor,
                    ),
                    _buildDivider(),
                    _buildMetricColumn(
                      icon: 'assets/icons/logos/timer.png',
                      value: totalThefts,
                      label: 'fuel_summary.thefts_detected'.tr(),
                      color: AppColors.kRed,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDivider() {
    return Container(
      height: SizeConfig.h(5.0),
      width: 1,
      color: AppColors.kGrey50.withValues(alpha: .3),
    );
  }

  Widget _buildMetricColumn({
    required String icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: SizeConfig.s(10.0),
            width: SizeConfig.s(10.0),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                icon,
                height: SizeConfig.s(5.0),
                width: SizeConfig.s(5.0),
                color: color,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.bar_chart_rounded,
                  color: color,
                  size: SizeConfig.s(5.0),
                ),
              ),
            ),
          ),
          SizedBox(height: SizeConfig.h(1.0)),
          CustomTextWidget(
            text: value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
            ),
          ),
          SizedBox(height: SizeConfig.h(0.4)),
          CustomTextWidget(
            text: label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.kborderGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
