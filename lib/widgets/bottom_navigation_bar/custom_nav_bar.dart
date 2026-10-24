import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/providers/nav_bar_provider.dart';

class CustomNavBar extends StatelessWidget {
  const CustomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SizeConfig.heightMultiplier * 9,
      child: Consumer<NavBarProvider>(
        builder: (context, value, child) {
          return BottomNavigationBar(
            elevation: 5,
            type: BottomNavigationBarType.fixed,
            currentIndex: value.isSelected,
            onTap: (index) => value.setIndex(index),
            selectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.kPrimary,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.kHintIconColor,
            ),
            selectedItemColor: AppColors.kPrimary,
            unselectedItemColor: AppColors.kHintIconColor,
            backgroundColor: AppColors.kWhite,
            iconSize: 22,
            items: [
              BottomNavigationBarItem(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedHome01,
                  color: AppColors.kHintIconColor,
                  size: 22,
                ),
                activeIcon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedHome01,
                  color: AppColors.kPrimary,
                  size: 22,
                ),
                label: 'default_screen_dialog.home'.tr(),
              ),
              BottomNavigationBarItem(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedCar02,
                  color: AppColors.kHintIconColor,
                  size: 22,
                ),
                activeIcon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedCar02,
                  color: AppColors.kPrimary,
                  size: 22,
                ),
                label: 'default_screen_dialog.vehicles'.tr(),
              ),
              BottomNavigationBarItem(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedMapsSquare02,
                  color: AppColors.kHintIconColor,
                  size: 22,
                ),
                activeIcon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedMapsSquare02,
                  color: AppColors.kPrimary,
                  size: 22,
                ),
                label: 'default_screen_dialog.live_map'.tr(),
              ),
              BottomNavigationBarItem(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedNotification01,
                  color: AppColors.kHintIconColor,
                  size: 22,
                ),
                activeIcon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedNotification01,
                  color: AppColors.kPrimary,
                  size: 22,
                ),
                label: 'alerts.title'.tr(),
              ),
              BottomNavigationBarItem(
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedSettings01,
                  color: AppColors.kHintIconColor,
                  size: 22,
                ),
                activeIcon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedSettings01,
                  color: AppColors.kPrimary,
                  size: 22,
                ),
                label: 'settings.title'.tr(),
              ),
            ],
          );
        },
      ),
    );
  }
}
