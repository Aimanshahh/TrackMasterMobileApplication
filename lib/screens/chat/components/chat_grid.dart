import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/chat/components/chat_grid_card.dart';
import 'package:track_master/screens/chat/live_chat/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/app_snackbar.dart';

class ChatGrid extends StatelessWidget {
  const ChatGrid({super.key});

  Future<void> _launch(BuildContext context, String urlString, String errorMessage) async {
    final Uri uri = Uri.parse(urlString);
    log('ChatGrid: Attempting to launch URL: $urlString');
    try {
      final bool launched = await launchUrl(
        uri,
        mode: urlString.startsWith('http')
            ? LaunchMode.externalApplication
            : LaunchMode.platformDefault,
      );
      if (!launched) {
        log('ChatGrid: launchUrl returned false for $urlString');
        if (context.mounted) {
          AppSnackbar.error(context, errorMessage);
        }
      } else {
        log('ChatGrid: Successfully launched $urlString');
      }
    } catch (e, stack) {
      log('ChatGrid: Error launching $urlString: $e', error: e, stackTrace: stack);
      if (context.mounted) {
        AppSnackbar.error(context, errorMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: SizeConfig.w(5.0),
      mainAxisSpacing: SizeConfig.h(2.5),
      childAspectRatio: 1.1,
      children: [
        ChatGridCard(
          icon: "assets/icons/chat/msg.png",
          title: "chat_screen.live_chat".tr(),
          iconColor: AppColors.referEmailBlue,
          onTap: () => Nav.to(const LiveChatScreen()),
        ),
        ChatGridCard(
          icon: "assets/icons/chat/whatsApp.png",
          title: "chat_screen.whatsapp".tr(),
          iconColor: AppColors.kWhatsAppGreen,
          onTap: () => _launch(
            context,
            "https://wa.me/923192803562",
            "chat_screen.err_whatsapp".tr(),
          ),
        ),
        ChatGridCard(
          icon: Icons.mail_outline_rounded,
          title: "chat_screen.email".tr(),
          iconColor: AppColors.kPrimary,
          onTap: () => _launch(
            context,
            "mailto:info@trackmaster.pk",
            "chat_screen.err_email".tr(),
          ),
        ),
        ChatGridCard(
          icon: "assets/icons/chat/headohone.png",
          title: "chat_screen.hotline".tr(),
          iconColor: AppColors.kBlack,
          onTap: () => _launch(
            context,
            "tel:03700072070",
            "chat_screen.err_hotline".tr(),
          ),
        ),
      ],
    );
  }
}
