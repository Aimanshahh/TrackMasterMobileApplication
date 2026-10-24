import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/notification_settings/components/notification_settings_list.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/navigations/nav.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.kAppBackground,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              backgroundColor: AppColors.kAppBackground,
              surfaceTintColor: AppColors.kTransparent,
              shadowColor: AppColors.kTransparent,
              elevation: 0,
              pinned: true,
              automaticallyImplyLeading: false,
              leading: Center(
                child: ZoomTapWidget(
                  onTap: () => Nav.back(),
                  child: Padding(
                    padding: EdgeInsets.all(SizeConfig.w(2.0)),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.kBlack,
                      size: SizeConfig.s(5.0),
                    ),
                  ),
                ),
              ),
              centerTitle: true,
              toolbarHeight: SizeConfig.h(8.5),
              title: Text(
                "settings.notification_settings".tr(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                ),
              ),
            ),
          ],
          body: const SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              children: [
                // Alert Settings list options
                NotificationSettingsList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
