import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/fuel_price_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// Error component displaying a retry button when fuel rates loading fails.
class FuelErrorState extends StatelessWidget {
  final String errorMessage;

  const FuelErrorState({
    super.key,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.all(6.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radius(4.0),
        border: Border.all(
          color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: Spacing.icon(10.0),
            color: AppColors.kerror,
          ),
          Spacing.y(1.5),
          CustomTextWidget(
            text: errorMessage.isNotEmpty ? errorMessage : 'Failed to load fuel rates',
            style: TextStyle(
              fontSize: Spacing.font(1.4),
              color: AppColors.kborderGrey,
            ),
            textAlign: TextAlign.center,
          ),
          Spacing.y(2.0),
          ZoomTapWidget(
            onTap: () {
              context.read<FuelPriceProvider>().fetchFuelPrices(
                    showLoader: true,
                    context: context,
                  );
            },
            child: Container(
              padding: Spacing.hv(4.0, 1.2),
              decoration: BoxDecoration(
                color: AppColors.kPrimary,
                borderRadius: Spacing.radius(2.0),
              ),
              child: const CustomTextWidget(
                text: 'Retry',
                style: TextStyle(
                  color: AppColors.kWhite,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
