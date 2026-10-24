import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/share_location_provider.dart';
import 'package:track_master/screens/map_screen/components/duration_selector_chips.dart';
import 'package:track_master/screens/map_screen/components/action_generation_button.dart';
import 'package:track_master/screens/map_screen/components/link_display_card.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Core structural bottom sheet component for generating and sharing live vehicle tracking links.
class ShareLocationBottomSheet extends StatelessWidget {
  const ShareLocationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.read<LocationProvider>();
    final activeVehicle = locationProvider.selectedVehicle;

    final shareLocationProvider = context.read<ShareLocationProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shareLocationProvider.selectDeviceId(activeVehicle?.id);
      shareLocationProvider.updateCurrentCoordinates(
        activeVehicle?.deviceData?.lat,
        activeVehicle?.deviceData?.lng,
      );
    });

    final String displayName = (activeVehicle?.plateNumber != null &&
            activeVehicle!.plateNumber!.isNotEmpty)
        ? activeVehicle.plateNumber!
        : (activeVehicle?.name ?? 'Unknown Vehicle');

    return Container(
      padding: Spacing.hv(5.0, 3.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radiusOnly(topLeft: 6.0, topRight: 6.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.12),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: SizeConfig.w(12.0),
              height: SizeConfig.h(0.5),
              decoration: BoxDecoration(
                color: AppColors.kgrey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Spacing.y(2.5),

          Text(
            'share_location.title'.tr(),
            style: TextStyle(
              fontSize: Spacing.font(2.2),
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
            ),
          ),
          Spacing.y(0.5),

          Row(
            children: [
              Icon(
                Icons.directions_car_filled_rounded,
                color: AppColors.kPrimary,
                size: Spacing.font(2.0),
              ),
              Spacing.x(1.5),
              Text(
                displayName,
                style: TextStyle(
                  fontSize: Spacing.font(1.5),
                  fontWeight: FontWeight.w700,
                  color: AppColors.kSubtitleColor,
                ),
              ),
            ],
          ),
          Spacing.y(3.0),

          Text(
            'share_location.location_type'.tr(),
            style: TextStyle(
              fontSize: Spacing.font(1.4),
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
            ),
          ),
          Spacing.y(1.5),
          Consumer<ShareLocationProvider>(
            builder: (context, provider, _) {
              return Row(
                children: [
                  Expanded(
                    child: _ShareModeChip(
                      label: 'share_location.live_location'.tr(),
                      isSelected:
                          provider.selectedMode == ShareLocationMode.live,
                      onTap: () =>
                          provider.selectMode(ShareLocationMode.live),
                    ),
                  ),
                  Spacing.x(2.0),
                  Expanded(
                    child: _ShareModeChip(
                      label: 'share_location.current_location'.tr(),
                      isSelected:
                          provider.selectedMode == ShareLocationMode.current,
                      onTap: () =>
                          provider.selectMode(ShareLocationMode.current),
                    ),
                  ),
                ],
              );
            },
          ),
          Spacing.y(3.0),

          Consumer<ShareLocationProvider>(
            builder: (context, provider, _) {
              final bool isLive =
                  provider.selectedMode == ShareLocationMode.live;
              if (!isLive) {
                return Spacing.y(3.5);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'share_location.select_duration'.tr(),
                    style: TextStyle(
                      fontSize: Spacing.font(1.4),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kBlack,
                    ),
                  ),
                  Spacing.y(1.5),
                  const DurationSelectorChips(),
                  Spacing.y(3.5),
                ],
              );
            },
          ),

          const ActionGenerationButton(),
          Spacing.y(3.0),

          const LinkDisplayCard(),

          Spacing.y(2.0),
        ],
      ),
    );
  }
}

class _ShareModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ShareModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Container(
        padding: Spacing.v(1.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.kPrimary.withValues(alpha: 0.12)
              : AppColors.kWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.kPrimary.withValues(alpha: 0.6)
                : AppColors.kLighterGreyBorderColor,
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? AppColors.kPrimary : AppColors.kSubtitleColor,
            fontWeight: FontWeight.bold,
            fontSize: Spacing.font(1.3),
          ),
        ),
      ),
    );
  }
}