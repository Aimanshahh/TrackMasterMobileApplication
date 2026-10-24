import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:track_master/providers/settings_provider.dart';
import 'package:track_master/screens/contact_us/components/contact_card.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/utils/app_snackbar.dart';

class ContactInfoList extends StatelessWidget {
  const ContactInfoList({super.key});

  Future<void> _launch(BuildContext context, String urlString, String errorMessage) async {
    final Uri uri = Uri.parse(urlString);
    log('ContactInfoList: Attempting to launch URL: $urlString');
    try {
      final bool launched = await launchUrl(
        uri,
        mode: urlString.startsWith('http')
            ? LaunchMode.externalApplication
            : LaunchMode.platformDefault,
      );
      if (!launched) {
        log('ContactInfoList: launchUrl returned false for $urlString');
        if (context.mounted) {
          AppSnackbar.error(context, errorMessage);
        }
      } else {
        log('ContactInfoList: Successfully launched $urlString');
      }
    } catch (e, stack) {
      log('ContactInfoList: Error launching $urlString: $e', error: e, stackTrace: stack);
      if (context.mounted) {
        AppSnackbar.error(context, errorMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SettingsProvider>(context, listen: false);
    return Column(
      children: [
        ListFadeSlideAnimation(
          index: 0,
          child: ContactCard(
            icon: Icons.support_agent_rounded,
            title: 'contact_us.support_24_7'.tr(),
            content: "0370-0072070",
            onTap: () => _launch(
              context,
              "tel:03700072070",
              'contact_us.err_phone_support'.tr(),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 1,
          child: ContactCard(
            icon: Icons.chat_rounded,
            title: 'contact_us.whatsapp_support'.tr(),
            content: "0319-2803562",
            onTap: () => _launch(
              context,
              "https://wa.me/923192803562",
              'contact_us.err_whatsapp'.tr(),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 2,
          child: ContactCard(
            icon: Icons.contact_phone_rounded,
            title: 'contact_us.sales_query'.tr(),
            content: "03390221291",
            onTap: () => _launch(
              context,
              "tel:03390221291",
              'contact_us.err_phone_sales'.tr(),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 3,
          child: ContactCard(
            icon: Icons.phone_rounded,
            title: 'contact_us.contact'.tr(),
            content: "021-38381033",
            onTap: () => _launch(
              context,
              "tel:02138381033",
              'contact_us.err_phone'.tr(),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 4,
          child: ContactCard(
            icon: Icons.email_rounded,
            title: 'contact_us.email_support'.tr(),
            content: "info@trackmaster.pk",
            onTap: () => _launch(
              context,
              "mailto:info@trackmaster.pk",
              'contact_us.err_email'.tr(),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 5,
          child: ContactCard(
            icon: Icons.language_rounded,
            title: 'contact_us.website'.tr(),
            content: "trackmaster.com.pk",
            onTap: () => _launch(
              context,
              "https://trackmaster.com.pk",
              'contact_us.err_website'.tr(),
            ),
          ),
        ),
        ListFadeSlideAnimation(
          index: 6,
          child: ContactCard(
            icon: Icons.feedback_rounded,
            title: 'complaint.title'.tr(),
            content: 'contact_us.complaint_desc'.tr(),
            onTap: () => provider.launchComplaintForm(context),
          ),
        ),
        ListFadeSlideAnimation(
          index: 7,
          child: ContactCard(
            icon: Icons.shopping_cart_rounded,
            title: 'contact_us.buy_tracker'.tr(),
            content: 'contact_us.buy_tracker_desc'.tr(),
            onTap: () => provider.launchBuyTrackerForm(context),
          ),
        ),
      ],
    );
  }
}
