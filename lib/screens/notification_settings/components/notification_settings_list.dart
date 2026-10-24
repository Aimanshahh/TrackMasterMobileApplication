import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/settings_provider.dart';
import 'package:track_master/screens/notification_settings/components/toggle_setting_row.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class NotificationSettingsList extends StatelessWidget {
  const NotificationSettingsList({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SettingsProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1: General Settings
        Padding(
          padding: EdgeInsets.only(
            left: SizeConfig.w(6.0),
            top: SizeConfig.h(2.0),
            bottom: SizeConfig.h(0.8),
          ),
          child: Text(
            'notification_settings.section_title'.tr(),
            style: TextStyle(
              color: AppColors.kborderGrey,
              fontSize: Spacing.font(1.4),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
        Container(
          margin: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(5.0),
            vertical: SizeConfig.h(0.8),
          ),
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.kBlack.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
            border: Border.all(color: AppColors.kGrey50.withValues(alpha: .2)),
          ),
          child: Column(
            children: [
              ListFadeSlideAnimation(
                index: 0,
                child: ToggleSettingRow(
                  title: 'notification_settings.notifications'.tr(),
                  value: provider.notificationsEnabled,
                  onChanged: (val) => provider.toggleNotifications(val),
                ),
              ),
              Divider(
                color: AppColors.kGrey50.withValues(alpha: .15),
                height: 1,
                indent: SizeConfig.w(6.0),
                endIndent: SizeConfig.w(6.0),
              ),
              ListFadeSlideAnimation(
                index: 1,
                child: ToggleSettingRow(
                  title: 'notification_settings.sound'.tr(),
                  value: provider.soundEnabled,
                  onChanged: (val) => provider.toggleSound(val),
                ),
              ),
              Divider(
                color: AppColors.kGrey50.withValues(alpha: .15),
                height: 1,
                indent: SizeConfig.w(6.0),
                endIndent: SizeConfig.w(6.0),
              ),
              ListFadeSlideAnimation(
                index: 2,
                child: ToggleSettingRow(
                  title: 'notification_settings.vibrate'.tr(),
                  value: provider.vibrateEnabled,
                  onChanged: (val) => provider.toggleVibrate(val),
                ),
              ),
              Divider(
                color: AppColors.kGrey50.withValues(alpha: .15),
                height: 1,
                indent: SizeConfig.w(6.0),
                endIndent: SizeConfig.w(6.0),
              ),
              ListFadeSlideAnimation(
                index: 3,
                child: ToggleSettingRow(
                  title: 'notification_settings.voice_assistance'.tr(),
                  value: provider.voiceAssistanceEnabled,
                  onChanged: (val) => provider.toggleVoiceAssistance(val),
                ),
              ),
            ],
          ),
        ),
        Spacing.y(3.0),
      ],
    );
  }
}
