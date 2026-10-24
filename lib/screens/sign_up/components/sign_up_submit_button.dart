import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/sign_up_provider.dart';
import 'package:track_master/widgets/button/footer_button.dart';

/// "Sign Up" submit button.
/// Reads [isLoading] from [SignUpProvider] via context.select so only
/// this widget rebuilds when loading state changes. All tap logic lives
/// in [SignUpProvider.submitForm].
class SignUpSubmitButton extends StatelessWidget {
  const SignUpSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLoading = context.select<SignUpProvider, bool>(
      (p) => p.isLoading,
    );

    return FadeInWidget(
      delay: 650,
      child: FooterButton(
        buttonText: 'auth.sign_up'.tr(),
        topPadding: 28,
        bottomPadding: 8,
        borderRadius: 100,
        isLoading: isLoading,
        onTap: isLoading
            ? () {}
            : () => context.read<SignUpProvider>().submitForm(context),
        btnColor: AppColors.kPrimary,
        txtColor: AppColors.kWhite,
      ),
    );
  }
}
