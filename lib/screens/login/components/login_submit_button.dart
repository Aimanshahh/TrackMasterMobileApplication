import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/sign_in_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/button/footer_button.dart';

/// The "Sign In" submit button.
///
/// Reads [isLoading] from [SignInProvider] and passes the loading state to
/// [FooterButton] so the spinner replaces the label during an API call.
/// All tap logic lives in [SignInProvider.submitForm].
class LoginSubmitButton extends StatelessWidget {
  const LoginSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLoading = context.select<SignInProvider, bool>(
      (p) => p.isLoading,
    );

    return FadeInWidget(
      delay: 500,
      child: FooterButton(
        buttonText: 'Sign In',
        topPadding: 24,
        bottomPadding: 8,
        borderRadius: 100,
        isLoading: isLoading,
        onTap: isLoading
            ? () {}
            : () => context.read<SignInProvider>().submitForm(context),
        btnColor: AppColors.kPrimary,
        txtColor: AppColors.kWhite,
      ),
    );
  }
}
