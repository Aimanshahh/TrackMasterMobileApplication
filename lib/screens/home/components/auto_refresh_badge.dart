import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/spacing.dart';

/// The 45s refresh badge trailing the Overview section.
///
/// Follows strict architecture rules:
///   - Reusable widget with Selector for selective rebuild
///   - White background, light grey border, red icon & text matching screenshot
class AutoRefreshBadge extends StatelessWidget {
  const AutoRefreshBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<VehiclesProvider, bool>(
      selector: (_, p) => p.isRefreshing,
      builder: (context, isRefreshing, _) {
        return ZoomTapWidget(
          onTap: () => context.read<VehiclesProvider>().refresh(),
          child: Container(
            padding: Spacing.hv(2.5, 0.8),
            decoration: BoxDecoration(
              color: AppColors.kWhite,
              borderRadius: Spacing.radius(5.0),
              border: Border.all(
                color: isRefreshing
                    ? AppColors.klightGreenColor.withValues(alpha: 0.5)
                    : AppColors.kLighterGreyBorderColor,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.kBlack.withValues(alpha: 0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                isRefreshing
                    ? SizedBox(
                        width: Spacing.icon(3.2),
                        height: Spacing.icon(3.2),
                        child: const CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: AppColors.klightGreenColor,
                        ),
                      )
                    : Icon(
                        Icons.refresh_rounded,
                        size: Spacing.icon(3.5),
                        color: AppColors.kPrimary,
                      ),
                Spacing.x(1.2),
                Text(
                  isRefreshing ? 'home.refreshing'.tr() : 'home.refresh_badge'.tr(),
                  style: TextStyle(
                    color: isRefreshing
                        ? AppColors.klightGreenColor
                        : AppColors.kPrimary,
                    fontSize: Spacing.font(1.4),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
