import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Date filter pill buttons: Today | Yesterday | Last Hours | Before 2 days |
/// Last 7 Days | Select Custom Date & Time.
///
/// Tapping "Select Custom Date & Time" opens the bottom sheet via the provider.
/// All other pills call [PlaybackProvider.selectFilter].
///
/// Architecture: pure UI — reads Provider, no logic, no setState.
class PlaybackFilterPills extends StatelessWidget {
  const PlaybackFilterPills({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> labels = [
      'playback.today'.tr(),
      'playback.yesterday'.tr(),
      'playback.last_hours'.tr(),
      'playback.before_2_days'.tr(),
      'playback.last_7_days'.tr(),
    ];

    return Consumer2<LocationProvider, PlaybackProvider>(
      builder: (context, locationProvider, playback, _) {
        final int? deviceId = locationProvider.selectedVehicle?.id;

        return Wrap(
          spacing: SizeConfig.w(2.5),
          runSpacing: SizeConfig.h(1.0),
          children: [
            // ── Date preset pills ──────────────────────────────────────────
            ...List.generate(labels.length, (index) {
              final bool isSelected = playback.filterIndex == index;
              return ZoomTapWidget(
                onTap: () {
                  if (deviceId != null) {
                    playback.selectFilter(index, deviceId);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: Spacing.hv(3.5, 1.0),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.kPrimary : AppColors.kWhite,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.kPrimary,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: Spacing.font(1.25),
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.kWhite
                          : AppColors.kPrimary,
                    ),
                  ),
                ),
              );
            }),

            // ── Custom Date & Time pill ────────────────────────────────────
            ZoomTapWidget(
              onTap: () {
                if (deviceId != null) {
                  playback.showCustomDateBottomSheet(
                    context,
                    deviceId: deviceId,
                  );
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: Spacing.hv(3.5, 1.0),
                decoration: BoxDecoration(
                  color: playback.filterIndex == -1
                      ? AppColors.kPrimary
                      : AppColors.kWhite,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.kPrimary,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  'playback.select_custom'.tr(),
                  style: TextStyle(
                    fontSize: Spacing.font(1.25),
                    fontWeight: FontWeight.w600,
                    color: playback.filterIndex == -1
                        ? AppColors.kWhite
                        : AppColors.kPrimary,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
