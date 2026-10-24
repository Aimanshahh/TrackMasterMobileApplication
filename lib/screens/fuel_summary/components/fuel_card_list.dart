import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/fuel_summary_provider.dart';
import 'package:track_master/screens/fuel_summary/components/fuel_vehicle_item_card.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// Wraps the list of vehicle item cards, rendering loading and empty states cleanly.
class FuelCardList extends StatelessWidget {
  const FuelCardList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FuelSummaryProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return SizedBox(
            height: SizeConfig.h(30.0),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.kPrimary),
              ),
            ),
          );
        }

        if (provider.hasError) {
          return SizedBox(
            height: SizeConfig.h(30.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.kRed,
                    size: 36,
                  ),
                  Spacing.y(1.0),
                  CustomTextWidget(
                    text: provider.errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.kborderGrey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (provider.summaries.isEmpty) {
          return SizedBox(
            height: SizeConfig.h(30.0),
            child: Center(
              child: CustomTextWidget(
                text: "fuel_summary.no_fuel_analytics".tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.kborderGrey,
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: provider.summaries.length,
          itemBuilder: (context, index) {
            final summary = provider.summaries[index];
            return FuelVehicleItemCard(summary: summary);
          },
        );
      },
    );
  }
}
