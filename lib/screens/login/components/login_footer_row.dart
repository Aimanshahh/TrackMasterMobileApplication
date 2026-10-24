import 'package:flutter/material.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/sign_up/screen.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// "Don't have an account? Sign up" footer row.
/// Navigation to the sign-up screen is the ONLY action here.
class LoginFooterRow extends StatelessWidget {
  const LoginFooterRow({super.key});

  @override
  Widget build(BuildContext context) {
    return FadeInWidget(
      delay: 650,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const CustomTextWidget(
            text: "Don't have an account? ",
            style: TextStyle(
              fontSize: 13,
              color: AppColors.kSubtitleColor,
            ),
          ),
          ZoomTapWidget(
            onTap: () => Nav.to(const SignUpScreen()),
            child: const CustomTextWidget(
              text: 'Sign up',
              style: TextStyle(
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
