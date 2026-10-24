import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/share_location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// The execution button that monitors loader flags and triggers structural link generation requests.
class ActionGenerationButton extends StatelessWidget {
  const ActionGenerationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShareLocationProvider>(
      builder: (context, provider, _) {
        final bool isGenerating = provider.isGeneratingLink;

        return ZoomTapWidget(
          onTap: isGenerating ? () {} : () => provider.generateShareLink(context),
          child: Container(
            width: double.infinity,
            height: SizeConfig.h(6.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.kPrimary,
                  AppColors.kBorderRed,
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.kPrimary.withValues(alpha: 0.35),
                  blurRadius: 12,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: isGenerating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.kWhite,
                      ),
                    )
                  : Text(
                      'share_location.generate_link'.tr(),
                      style: TextStyle(
                        color: AppColors.kWhite,
                        fontSize: Spacing.font(1.6),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
