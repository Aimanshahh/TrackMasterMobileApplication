import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/buy_tracker_provider.dart';

class BuyTrackerSubmitButton extends StatelessWidget {
  const BuyTrackerSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BuyTrackerProvider>(
      builder: (context, provider, child) {
        final bool isLoading = provider.isLoading;

        return ZoomTapWidget(
          onTap: isLoading
              ? null
              : () {
                  provider.submitBuyTrackerForm(context);
                },
          child: Opacity(
            opacity: isLoading ? 0.7 : 1.0,
            child: Container(
              height: 52,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppColors.kHeaderGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.kPrimary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'buy_tracker_screen.submit_request'.tr(),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.kWhite,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
