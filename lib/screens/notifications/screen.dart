import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/notifications/components/notifications_list.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.kAppBackground,
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverAppBar(
              backgroundColor: AppColors.kAppBackground,
              surfaceTintColor: Colors.transparent,
              shadowColor: Colors.transparent,
              elevation: 0,
              pinned: true,
              automaticallyImplyLeading: false,
              centerTitle: false,
              toolbarHeight: SizeConfig.h(11.0),
              title: Padding(
                padding: Spacing.only(left: 2.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'notifications.title'.tr(),
                      style: TextStyle(
                        color: AppColors.kBlack,
                        fontSize: Spacing.font(3.0),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'notifications.subtitle'.tr(),
                      style: TextStyle(
                        color: AppColors.kSubtitleColor,
                        fontSize: Spacing.font(1.5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          body: const NotificationsList(),
        ),
      ),
    );
  }
}
