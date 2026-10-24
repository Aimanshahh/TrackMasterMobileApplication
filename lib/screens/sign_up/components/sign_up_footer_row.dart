import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// "Already have an account? Login" footer row.
/// Navigation is the ONLY action here — no provider needed.
class SignUpFooterRow extends StatelessWidget {
  const SignUpFooterRow({super.key});

  @override
  Widget build(BuildContext context) {
    return FadeInWidget(
      delay: 750,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CustomTextWidget(
            text: 'auth.already_have_account'.tr(),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.kSubtitleColor,
            ),
          ),
          ZoomTapWidget(
            onTap: () => Nav.back(),
            child: CustomTextWidget(
              text: 'auth.login'.tr(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.kPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
