import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/settings/components/settings_header.dart';
import 'package:track_master/screens/settings/components/settings_options_list.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                      'settings.title'.tr(),
                      style: TextStyle(
                        color: AppColors.kBlack,
                        fontSize: Spacing.font(3.0),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'settings.subtitle'.tr(),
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
          body: const SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              children: [
                SettingsHeader(),
                SettingsOptionsList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
