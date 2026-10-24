import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/sign_in_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// "Forgot Password?" link, right-aligned.
/// Placeholder tap — real flow can be added without touching the screen file.
class ForgotPasswordLink extends StatelessWidget {
  const ForgotPasswordLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ZoomTapWidget(
        onTap: () {
          // TODO: wire to forgot-password flow
        },
        child: Padding(
          padding: Spacing.only(top: 0.5, bottom: 0.5),
          child: const CustomTextWidget(
            text: 'Forgot Password?',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.kPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
