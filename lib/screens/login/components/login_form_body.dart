import 'package:flutter/material.dart';
import 'package:track_master/screens/login/components/forgot_password_link.dart';
import 'package:track_master/screens/login/components/login_email_field.dart';
import 'package:track_master/screens/login/components/login_password_field.dart';
import 'package:track_master/screens/login/components/login_submit_button.dart';
import 'package:track_master/utils/spacing.dart';

/// Composes the email field, password field, forgot-password link,
/// and the submit button into one logical form body section.
/// Each child is a standalone component — this acts as a layout coordinator only.
class LoginFormBody extends StatelessWidget {
  const LoginFormBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const LoginEmailField(),
        Spacing.y(2.0),
        const LoginPasswordField(),
        Spacing.y(1.0),
        const ForgotPasswordLink(),
        const LoginSubmitButton(),
      ],
    );
  }
}
