import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/screens/playback/detail_screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Horizontal date selector for the Playback screen.
///
/// Architecture rules:
///  - No props required — reads [PlaybackProvider.selectedDateIndex] for
///    selected state so no ValueNotifier is created in the UI build method.
///  - On date tap: calls [PlaybackProvider.selectDateIndex] + [loadRoute],
///    then navigates to [PlaybackDetailScreen].
///  - All tap widgets use [ZoomTapWidget].
///  - All colors use [AppColors].
///  - All sizes use [SizeConfig] / [Spacing].
class PlaybackDateRow extends StatelessWidget {
  const PlaybackDateRow({super.key});

  Future<void> _onCalendarTap(BuildContext context,
      LocationProvider locationProvider, PlaybackProvider playback) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.kPrimary,
              onPrimary: AppColors.kWhite,
              onSurface: AppColors.kBlack,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.kPrimary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && context.mounted) {
      playback.selectDateIndex(-1); // Clear selection since it is a custom date
      final vehicle = locationProvider.selectedVehicle;
      if (vehicle?.id != null) {
        playback.loadRoute(vehicle!.id!, picked);
      }
      Nav.to(const PlaybackDetailScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Last 7 days, most recent first
    final DateTime now = DateTime.now();
    final List<DateTime> dates =
        List.generate(7, (i) => now.subtract(Duration(days: i)));

    return Container(
      height: SizeConfig.h(11.5),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: Spacing.v(1.2),
      child: Consumer2<LocationProvider, PlaybackProvider>(
        builder: (context, locationProvider, playback, _) {
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: Spacing.h(4.0),
            itemCount: dates.length + 1, // Prepend the calendar picker button
            itemBuilder: (context, index) {
              if (index == 0) {
                // Calendar button tile to select any previous date
                return ZoomTapWidget(
                  onTap: () => _onCalendarTap(context, locationProvider, playback),
                  child: Container(
                    width: SizeConfig.w(17.5),
                    margin: Spacing.h(1.0),
                    decoration: BoxDecoration(
                      color: AppColors.kWhite,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.kGrey50.withValues(alpha: 0.3),
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          color: AppColors.kPrimary,
                          size: Spacing.font(2.0),
                        ),
                        Spacing.y(0.2),
                        Text(
                          'playback.select'.tr(),
                          style: TextStyle(
                            fontSize: Spacing.font(1.2),
                            fontWeight: FontWeight.bold,
                            color: AppColors.kBlack,
                          ),
                        ),
                        Text(
                          'playback.date'.tr(),
                          style: TextStyle(
                            fontSize: Spacing.font(1.1),
                            color: AppColors.kgrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Shift index by 1 for the dates list
              final DateTime date = dates[index - 1];
              final bool isSelected = playback.selectedDateIndex == (index - 1);

              final String dayLabel = (index - 1) == 0
                  ? 'playback.today'.tr()
                  : DateFormat('E', context.locale.toString()).format(date);
              final String dayNum =
                  DateFormat('d', context.locale.toString()).format(date);
              final String monthLabel =
                  DateFormat('MMM', context.locale.toString()).format(date);

              return ZoomTapWidget(
                onTap: () {
                  playback.selectDateIndex(index - 1);
                  final vehicle = locationProvider.selectedVehicle;
                  if (vehicle?.id != null) {
                    playback.loadRoute(vehicle!.id!, date);
                  }
                  Nav.to(const PlaybackDetailScreen());
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: SizeConfig.w(17.5),
                  margin: Spacing.h(1.0),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.kPrimary : AppColors.kWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.kPrimary
                          : AppColors.kGrey50.withValues(alpha: 0.3),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        dayLabel,
                        style: TextStyle(
                          fontSize: Spacing.font(1.3),
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? AppColors.kWhite
                              : AppColors.kBlack,
                        ),
                      ),
                      Spacing.y(0.2),
                      Text(
                        dayNum,
                        style: TextStyle(
                          fontSize: Spacing.font(1.6),
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? AppColors.kWhite
                              : AppColors.kBlack,
                        ),
                      ),
                      Spacing.y(0.2),
                      Text(
                        monthLabel,
                        style: TextStyle(
                          fontSize: Spacing.font(1.2),
                          color: isSelected
                              ? AppColors.kWhite.withValues(alpha: 0.85)
                              : AppColors.kgrey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
