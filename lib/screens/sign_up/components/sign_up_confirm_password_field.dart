import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/sign_up_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/widgets/text_field/custom_text_field.dart';

/// Confirm Password label + obscured text field.
/// Maps to the API field: `"password_confirmation"`.
class SignUpConfirmPasswordField extends StatelessWidget {
  const SignUpConfirmPasswordField({super.key});

  @override
  Widget build(BuildContext context) {
    final SignUpProvider provider = context.read<SignUpProvider>();

    return FadeInWidget(
      delay: 500,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CustomTextWidget(
            text: 'auth.confirm_password'.tr(),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.kSubtitleColor,
            ),
          ),
          Spacing.y(0.75),
          CustomTextField(
            textEditingController: provider.confirmPasswordController,
            hintText: 'auth.re_enter_password'.tr(),
            obscureText: true,
            prefixIcon: const HugeIcon(
              icon: HugeIcons.strokeRoundedLock,
              color: AppColors.kHintIconColor,
              size: 18,
            ),
            filledColor: AppColors.kGreyFillColor,
            hasPrefix: true,
            noBorder: true,
            padding:
                Spacing.only(left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
          ),
        ],
      ),
    );
  }
}
