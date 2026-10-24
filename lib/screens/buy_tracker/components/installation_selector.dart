import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/buy_tracker_provider.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class InstallationSelector extends StatelessWidget {
  const InstallationSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BuyTrackerProvider>(
      builder: (context, provider, child) {
        final bool isYes = provider.selectedNeedInstallation == 'Yes';
        final bool isNo = provider.selectedNeedInstallation == 'No';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'buy_tracker_screen.need_installation'.tr()} *',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.kgrey,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _buildInstallationCard(
                    context: context,
                    title: 'buy_tracker_screen.yes'.tr(),
                    subtitle: 'buy_tracker_screen.yes_desc'.tr(),
                    icon: Icons.build_circle_outlined,
                    isSelected: isYes,
                    onTap: () => provider.setNeedInstallation("Yes"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInstallationCard(
                    context: context,
                    title: 'buy_tracker_screen.no'.tr(),
                    subtitle: 'buy_tracker_screen.no_desc'.tr(),
                    icon: Icons.no_accounts_outlined,
                    isSelected: isNo,
                    onTap: () => provider.setNeedInstallation("No"),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildInstallationCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ZoomTapWidget(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.kPrimary.withValues(alpha: 0.05)
              : AppColors.kGreyFillColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.kPrimary : AppColors.kgrey.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.kPrimary : AppColors.kgrey,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.kPrimary : AppColors.kBlack,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      color: isSelected
                          ? AppColors.kPrimary.withValues(alpha: 0.8)
                          : AppColors.kborderGrey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
