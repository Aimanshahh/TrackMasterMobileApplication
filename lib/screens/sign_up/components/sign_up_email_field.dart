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

/// Email label + text field for the sign-up flow.
class SignUpEmailField extends StatelessWidget {
  const SignUpEmailField({super.key});

  @override
  Widget build(BuildContext context) {
    final SignUpProvider provider = context.read<SignUpProvider>();

    return FadeInWidget(
      delay: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CustomTextWidget(
            text: 'auth.email'.tr(),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.kSubtitleColor,
            ),
          ),
          Spacing.y(0.75),
          CustomTextField(
            textEditingController: provider.emailController,
            hintText: 'auth.enter_email'.tr(),
            keyboardType: TextInputType.emailAddress,
            prefixIcon: const HugeIcon(
              icon: HugeIcons.strokeRoundedMail01,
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
