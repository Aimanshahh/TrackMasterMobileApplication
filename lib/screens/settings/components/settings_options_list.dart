import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/providers/settings_provider.dart';
import 'package:track_master/screens/report/screen.dart';
import 'package:track_master/screens/settings/components/setting_option_card.dart';
import 'package:track_master/screens/settings/components/language_dialog.dart';
import 'package:track_master/screens/settings/components/logout_dialog.dart';
import 'package:track_master/screens/settings/components/bank_details_dialog.dart';
import 'package:track_master/screens/notifications/screen.dart';
import 'package:track_master/screens/alerts_management/screen.dart';
import 'package:track_master/screens/notification_settings/screen.dart';
import 'package:track_master/screens/contact_us/screen.dart';
import 'package:track_master/screens/faqs/screen.dart';
import 'package:track_master/screens/privacy_policy/screen.dart';
import 'package:track_master/screens/terms_of_use/screen.dart';
import 'package:track_master/screens/chat/screen.dart';
import 'package:track_master/screens/fuel_summary/screen.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

import 'package:track_master/widgets/default_screen_dialog.dart';

class SettingsOptionsList extends StatelessWidget {
  const SettingsOptionsList({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SettingsProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── SECTION: TRACKING & ACTIVITY ─────────────────────────────────────
        ListFadeSlideAnimation(
          index: 0,
          child: Padding(
            padding: EdgeInsets.only(
              left: SizeConfig.w(4.5),
              top: SizeConfig.h(2.0),
              bottom: SizeConfig.h(0.8),
            ),
            child: Text(
              'settings.tracking_activity'.tr(),
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.5,
                fontWeight: FontWeight.bold,
                color: AppColors.kborderGrey,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 1,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedNotification01,
            title: 'settings.alerts'.tr(),
            subtitle: 'settings.alerts_subtitle'.tr(),
            onTap: () {
              Nav.to(const AlertsManagementScreen());
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 2,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedAnalytics01,
            title: 'settings.reports'.tr(),
            subtitle: 'settings.reports_subtitle'.tr(),
            onTap: () {
              Nav.to(const ReportScreen());
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 3,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedGasStove,
            title: 'settings.fuel_summary'.tr(),
            subtitle: 'settings.fuel_summary_subtitle'.tr(),
            onTap: () {
              Nav.to(const FuelSummaryScreen());
            },
          ),
        ),

        // ─── SECTION: APP PREFERENCES ───────────────────────────────────────
        ListFadeSlideAnimation(
          index: 4,
          child: Padding(
            padding: EdgeInsets.only(
              left: SizeConfig.w(4.5),
              top: SizeConfig.h(2.5),
              bottom: SizeConfig.h(0.8),
            ),
            child: Text(
              'settings.app_preferences'.tr(),
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.5,
                fontWeight: FontWeight.bold,
                color: AppColors.kborderGrey,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 5,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedSettings01,
            title: 'settings.notification_settings'.tr(),
            subtitle: 'settings.notification_settings_subtitle'.tr(),
            onTap: () {
              Nav.to(const NotificationSettingsScreen());
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 6,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedSmartPhone01,
            title: 'settings.default_screen'.tr(),
            subtitle: 'settings.default_screen_subtitle'.tr(),
            onTap: () {
              DefaultScreenDialog.show(context);
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 7,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedGlobal,
            title: 'settings.change_language'.tr(),
            subtitle: 'settings.change_language_subtitle'.tr(args: [provider.selectedLanguage]),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const LanguageDialog(),
              );
            },
          ),
        ),

        // ─── SECTION: SUPPORT & SERVICES ─────────────────────────────────────
        ListFadeSlideAnimation(
          index: 8,
          child: Padding(
            padding: EdgeInsets.only(
              left: SizeConfig.w(4.5),
              top: SizeConfig.h(2.5),
              bottom: SizeConfig.h(0.8),
            ),
            child: Text(
              'settings.support_services'.tr(),
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.5,
                fontWeight: FontWeight.bold,
                color: AppColors.kborderGrey,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 9,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedShoppingCart01,
            title: 'settings.buy_tracker'.tr(),
            subtitle: 'settings.buy_tracker_subtitle'.tr(),
            onTap: () {
              provider.launchBuyTrackerForm(context);
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 10,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedBank,
            title: 'settings.pay_now'.tr(),
            subtitle: 'settings.pay_now_subtitle'.tr(),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const BankDetailsDialog(),
              );
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 11,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedAlertCircle,
            title: 'settings.register_complaint'.tr(),
            subtitle: 'settings.register_complaint_subtitle'.tr(),
            onTap: () {
              provider.launchComplaintForm(context);
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 12,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedChat01,
            title: 'settings.chat'.tr(),
            subtitle: 'settings.chat_subtitle'.tr(),
            onTap: () {
              Nav.to(const ChatScreen());
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 13,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedCall,
            title: 'settings.contact_us'.tr(),
            subtitle: 'settings.contact_us_subtitle'.tr(),
            onTap: () {
              Nav.to(const ContactUsScreen());
            },
          ),
        ),

        // ─── SECTION: FAQS & LEGAL ──────────────────────────────────────────
        ListFadeSlideAnimation(
          index: 14,
          child: Padding(
            padding: EdgeInsets.only(
              left: SizeConfig.w(4.5),
              top: SizeConfig.h(2.5),
              bottom: SizeConfig.h(0.8),
            ),
            child: Text(
              'settings.faqs_legal'.tr(),
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.5,
                fontWeight: FontWeight.bold,
                color: AppColors.kborderGrey,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 15,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedFileQuestionMark,
            title: 'settings.faqs'.tr(),
            subtitle: 'settings.faqs_subtitle'.tr(),
            onTap: () {
              Nav.to(const FaqsScreen());
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 16,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedShield01,
            title: 'settings.privacy_policy'.tr(),
            subtitle: 'settings.privacy_policy_subtitle'.tr(),
            onTap: () {
              Nav.to(const PrivacyPolicyScreen());
            },
          ),
        ),
        ListFadeSlideAnimation(
          index: 17,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedNote01,
            title: 'settings.terms_of_use'.tr(),
            subtitle: 'settings.terms_of_use_subtitle'.tr(),
            onTap: () {
              Nav.to(const TermsOfUseScreen());
            },
          ),
        ),

        // ─── SECTION: ACCOUNT ────────────────────────────────────────────────
        ListFadeSlideAnimation(
          index: 18,
          child: Padding(
            padding: EdgeInsets.only(
              left: SizeConfig.w(4.5),
              top: SizeConfig.h(2.5),
              bottom: SizeConfig.h(0.8),
            ),
            child: Text(
              'settings.account'.tr(),
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.5,
                fontWeight: FontWeight.bold,
                color: AppColors.kborderGrey,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 19,
          child: SettingOptionCard(
            icon: HugeIcons.strokeRoundedLogout01,
            title: 'settings.logout'.tr(),
            subtitle: 'settings.logout_subtitle'.tr(),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const LogoutDialog(),
              );
            },
          ),
        ),
        Spacing.y(3.0),
      ],
    );
  }
}
