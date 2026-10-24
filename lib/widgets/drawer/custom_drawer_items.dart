import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/providers/drawer_provider.dart';
import 'package:track_master/screens/chat/screen.dart';
import 'package:track_master/screens/dashboard/screen.dart';
import 'package:track_master/screens/fuel_summary/screen.dart';
import 'package:track_master/screens/location/screen.dart';
import 'package:track_master/screens/notifications/screen.dart';
import 'package:track_master/screens/profile/screen.dart';
import 'package:track_master/screens/report/screen.dart';
import 'package:track_master/screens/vehicle_summary/screen.dart';
import 'package:track_master/screens/vehicles/screen.dart';

class CustomDrawerItems extends StatelessWidget {
  const CustomDrawerItems({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _createDrawerItem(
            context: context,
            icon: Icons.dashboard,
            text: 'dashboard.title'.tr(),
            index: 1,
            targetScreen: const DashboardScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.directions_car,
            text: 'vehicles.title'.tr(),
            index: 2,
            targetScreen: const VehiclesScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.notifications,
            text: 'notifications.title'.tr(),
            index: 3,
            targetScreen: const NotificationsScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.person,
            text: 'profile.title'.tr(),
            index: 4,
            targetScreen: const ProfileScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.chat,
            text: 'chat_screen.title'.tr(),
            index: 5,
            targetScreen: const ChatScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.report,
            text: 'report.title'.tr(),
            index: 6,
            targetScreen: const ReportScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.summarize,
            text: 'fuel_summary.title'.tr(),
            index: 7,
            targetScreen: const FuelSummaryScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.location_pin,
            text: 'location.title'.tr(),
            index: 8,
            targetScreen: const LocationScreen(),
          ),
          _createDrawerItem(
            context: context,
            icon: Icons.track_changes,
            text: 'vehicle_summary.title'.tr(),
            index: 9,
            targetScreen: const VehicleSummaryScreen(),
          ),
        ],
      ),
    );
  }

  Widget _createDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String text,
    required int index,
    required Widget targetScreen,
  }) {
    final provider = Provider.of<DrawerProvider>(context);
    bool selected = provider.selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ZoomTapWidget(
        onTap: () {
          provider.setSelectedIndex(index);
          Nav.back(); // Close drawer
          Nav.to(targetScreen);
        },
        child: Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.skyBlueColor : AppColors.kTransparent,
            borderRadius: BorderRadius.circular(30.0),
          ),
          child: ListTile(
            selected: selected,
            selectedColor: AppColors.kWhite,
            leading: Icon(icon, color: selected ? AppColors.kWhite : AppColors.kgrey),
            title: Text(
              text,
              style: TextStyle(
                color: selected ? AppColors.kWhite : AppColors.kgrey,
                fontSize: 16,
              ),
            ),
            tileColor: AppColors.yellowishBrownColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            enabled: false, // Disables standard gesture behavior on ListTile so ZoomTapWidget receives it cleanly
          ),
        ),
      ),
    );
  }
}
