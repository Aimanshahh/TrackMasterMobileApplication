import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/providers/playback_provider.dart';
import 'package:track_master/screens/playback/detail_screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Top app bar for the Playback entry screen.
///
/// Architecture rules:
///  - No callback props — interaction logic is self-contained in this component.
///  - Date picker result is immediately handed to [PlaybackProvider].
///  - All colors use [AppColors] — zero raw Color() literals.
///  - All clickable elements use [ZoomTapWidget].
class PlaybackAppBar extends StatelessWidget {
  const PlaybackAppBar({super.key});

  Future<void> _onCalendarTap(BuildContext context) async {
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
      final locationProvider =
          Provider.of<LocationProvider>(context, listen: false);
      final playback =
          Provider.of<PlaybackProvider>(context, listen: false);
      final vehicle = locationProvider.selectedVehicle;

      playback.selectDateIndex(-1); // Clear selection since it is a custom date
      if (vehicle?.id != null) {
        playback.loadRoute(vehicle!.id!, picked);
      }
      Nav.to(const PlaybackDetailScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, _) {
        final vehicle = locationProvider.selectedVehicle;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back button
            ZoomTapWidget(
              onTap: () => Nav.back(),
              child: Container(
                height: SizeConfig.s(10.5),
                width: SizeConfig.s(10.5),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kBlack.withValues(alpha: 0.12),
                      spreadRadius: 1,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.kBlack,
                    size: Spacing.font(2.0),
                  ),
                ),
              ),
            ),

            // Vehicle name / screen title
            Text(
              vehicle != null
                  ? (vehicle.plateNumber?.isNotEmpty == true
                      ? vehicle.plateNumber!
                      : vehicle.name)
                  : 'Playback',
              style: TextStyle(
                color: AppColors.kBlack,
                fontSize: Spacing.font(2.4),
                fontWeight: FontWeight.bold,
              ),
            ),

            // Calendar date-picker button
            ZoomTapWidget(
              onTap: () => _onCalendarTap(context),
              child: Container(
                height: SizeConfig.s(10.5),
                width: SizeConfig.s(10.5),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kBlack.withValues(alpha: 0.12),
                      spreadRadius: 1,
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.kBlack,
                    size: Spacing.font(2.2),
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
