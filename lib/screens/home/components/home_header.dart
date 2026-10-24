import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/notifications/screen.dart';
import 'package:track_master/utils/spacing.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.v(1.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Logo and text
          Row(
            children: [
              SizedBox(
                width: Spacing.icon(15.0),
                height: Spacing.icon(15.0),
                child: Image.asset(
                  'assets/icons/logos/logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              Spacing.x(3.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'app.name'.tr(),
                    style: TextStyle(
                      color: AppColors.kBlack,
                      fontSize: Spacing.font(2.1),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'app.tagline'.tr(),
                    style: TextStyle(
                      color: AppColors.kSubtitleColor,
                      fontSize: Spacing.font(1.5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Right: Notification Bell Button
          ZoomTapWidget(
            onTap: () => Nav.to(const NotificationsScreen()),
            child: Container(
              padding: Spacing.all(3.0),
              decoration: BoxDecoration(
                color: AppColors.kWhite,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.kLighterGreyBorderColor,
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.kBlack.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.kBlack,
                    size: Spacing.icon(5.5),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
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
      ),
    );
  }
}
