import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/animations/slide_in_from_bottom_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/constants/icons.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// Logo + "Sign Up" title + subtitle. Purely presentational.
class SignUpHeader extends StatelessWidget {
  const SignUpHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        FadeInWidget(
          delay: 0,
          duration: const Duration(milliseconds: 700),
          child: Container(
            margin: Spacing.only(top: 10.0),
            alignment: Alignment.topCenter,
            child: Image.asset(
              AppIcons.logo,
              height: SizeConfig.h(7.5),
            ),
          ),
        ),
        Spacing.y(4.0),
        SlideInFromBottomAnimation(
          delay: 100,
          duration: const Duration(milliseconds: 500),
          child: Column(
            children: <Widget>[
              CustomTextWidget(
                text: 'auth.sign_up_title'.tr(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.kBlack,
                ),
              ),
              Spacing.y(0.5),
              CustomTextWidget(
                text: 'auth.create_account'.tr(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                  color: AppColors.kSubtitleColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
