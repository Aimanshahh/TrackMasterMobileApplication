import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/screens/notifications/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Redesigned Live Map Header.
///
/// Follows strict architecture rules:
///   - Exact mirror-to-mirror replication of design header
///   - Integrated menu opening and notifications navigation
///   - Consumer layout to dynamically display vehicle name/state when selected
class LocationAppBar extends StatelessWidget {
  const LocationAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.canPop(context);

    return Consumer<LocationProvider>(
      builder: (context, provider, child) {
        final vehicle = provider.selectedVehicle;
        final String titleText = vehicle != null
            ? (vehicle.plateNumber?.isNotEmpty == true
                ? vehicle.plateNumber!
                : vehicle.name)
            : "Live Tracking";

        final bool isOnline = vehicle?.isOnline ?? false;
        final Color dotColor = vehicle != null
            ? (isOnline ? AppColors.klightGreenColor : AppColors.kRed)
            : AppColors.kPrimary;

        final String subtitleText = vehicle != null
            ? (isOnline ? "Online" : "Offline")
            : "Real-time vehicle location";

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left Button: Menu (or back if nested)
            ZoomTapWidget(
              onTap: () {
                if (canPop) {
                  Nav.back();
                } else {
                  Scaffold.of(context).openDrawer();
                }
              },
              child: Container(
                height: SizeConfig.s(11.0),
                width: SizeConfig.s(11.0),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: Spacing.radius(3.0),
                  border: Border.all(
                    color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kBlack.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    canPop ? Icons.arrow_back_ios_new_rounded : Icons.menu_rounded,
                    color: AppColors.kBlack,
                    size: Spacing.icon(5.5),
                  ),
                ),
              ),
            ),

            // Center Title & Subtitle Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    titleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.kBlack,
                      fontSize: Spacing.font(2.1),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Spacing.y(0.5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: Spacing.icon(1.8),
                        height: Spacing.icon(1.8),
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Spacing.x(1.5),
                      Text(
                        subtitleText,
                        style: TextStyle(
                          color: AppColors.kSubtitleColor,
                          fontSize: Spacing.font(1.4),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Right Button: Notification Bell
            ZoomTapWidget(
              onTap: () => Nav.to(const NotificationsScreen()),
              child: Container(
                height: SizeConfig.s(11.0),
                width: SizeConfig.s(11.0),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: Spacing.radius(3.0),
                  border: Border.all(
                    color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.5),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kBlack.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.kBlack,
                        size: Spacing.icon(5.5),
                      ),
                    ),
                    Positioned(
                      right: Spacing.icon(1.5),
                      top: Spacing.icon(1.5),
                      child: Container(
                        width: Spacing.icon(1.8),
                        height: Spacing.icon(1.8),
                        decoration: const BoxDecoration(
                          color: AppColors.kPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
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
}
