import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/share_location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Renders a premium horizontally-scrollable list of selectable duration chips.
class DurationSelectorChips extends StatelessWidget {
  const DurationSelectorChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShareLocationProvider>(
      builder: (context, provider, _) {
        return SizedBox(
          height: SizeConfig.h(5.5),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: provider.durationChoices.length,
            separatorBuilder: (_, __) => Spacing.x(2.0),
            itemBuilder: (context, index) {
              final int hours = provider.durationChoices[index];
              final bool isSelected = provider.selectedDurationHours == hours;
              final String label = hours == 1 ? 'share_location.hour'.tr() : 'share_location.hours'.tr(args: [hours.toString()]);

              return ZoomTapWidget(
                onTap: () => provider.selectDuration(hours),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.w(4.5),
                    vertical: SizeConfig.h(0.8),
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.kPrimary : AppColors.kWhite,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.kPrimary
                          : AppColors.kLighterGreyBorderColor,
                      width: isSelected ? 1.5 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? AppColors.kPrimary.withValues(alpha: 0.25)
                            : AppColors.kBlack.withValues(alpha: 0.04),
                        blurRadius: isSelected ? 8 : 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: Spacing.font(1.4),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? AppColors.kWhite : AppColors.kSubtitleColor,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
