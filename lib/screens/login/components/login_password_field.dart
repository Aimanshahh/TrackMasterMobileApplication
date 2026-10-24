import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/sign_in_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/widgets/text_field/custom_text_field.dart';

/// Renders the Password label + obscured text field with show/hide toggle.
/// The obscure-toggle state lives in [SignInProvider.obscurePassword] and is
/// reflected here via [ValueListenableBuilder] — zero setState, zero logic.
class LoginPasswordField extends StatelessWidget {
  const LoginPasswordField({super.key});

  @override
  Widget build(BuildContext context) {
    final SignInProvider provider = context.read<SignInProvider>();

    return FadeInWidget(
      delay: 350,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const CustomTextWidget(
            text: 'Password',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.kSubtitleColor,
            ),
          ),
          Spacing.y(0.75),
          // [CustomTextField] handles obscure toggle internally when
          // obscureText: true is passed, so we simply bind the controller.
          CustomTextField(
            textEditingController: provider.passwordController,
            hintText: 'Enter your password',
            obscureText: true,
            prefixIcon: const HugeIcon(
              icon: HugeIcons.strokeRoundedLock,
              color: AppColors.kHintIconColor,
              size: 18,
            ),
            filledColor: AppColors.kGreyFillColor,
            hasPrefix: true,
            noBorder: true,
            padding: Spacing.only(left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
          ),
        ],
      ),
    );
  }
}
