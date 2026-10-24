import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/complaint_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/navigations/nav.dart';

class ComplaintTypeSelector extends StatelessWidget {
  const ComplaintTypeSelector({super.key});

  String _getLocalizedType(String type) {
    if (type == 'Location Issue') return 'complaint.location_issue'.tr();
    if (type == 'Not Reporting') return 'complaint.not_reporting'.tr();
    if (type == 'Alerts not receiving') return 'complaint.alerts_not_receiving'.tr();
    if (type == 'No Geo Fence Calls Received') return 'complaint.no_geofence'.tr();
    return type;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> options = [
      'Location Issue',
      'Not Reporting',
      'Alerts not receiving',
      'No Geo Fence Calls Received',
    ];

    return Consumer<ComplaintProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'complaint.type_label'.tr()} *',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.kgrey,
              ),
            ),
            const SizedBox(height: 4),
            ZoomTapWidget(
              onTap: () {
                _showTypeSelectorBottomSheet(context, provider, options);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.kGreyFillColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.kgrey.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getLocalizedType(provider.selectedComplaintType),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.kBlack,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowDown01,
                      color: AppColors.kHintIconColor,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTypeSelectorBottomSheet(
    BuildContext context,
    ComplaintProvider provider,
    List<String> options,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.kAppBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.kgrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'complaint.select_type'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.kBlack,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Divider(color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5), height: 1),
              ...options.map((option) {
                final bool isSelected = provider.selectedComplaintType == option;
                return ZoomTapWidget(
                  onTap: () {
                    provider.setComplaintType(option);
                    Nav.back();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.kPrimary.withValues(alpha: 0.05)
                          : Colors.transparent,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _getLocalizedType(option),
                          style: TextStyle(
                            fontSize: 14,
                            color: isSelected ? AppColors.kPrimary : AppColors.kBlack,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.kPrimary,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
