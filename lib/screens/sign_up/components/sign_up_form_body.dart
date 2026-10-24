import 'package:flutter/material.dart';
import 'package:track_master/screens/sign_up/components/sign_up_confirm_password_field.dart';
import 'package:track_master/screens/sign_up/components/sign_up_email_field.dart';
import 'package:track_master/screens/sign_up/components/sign_up_password_field.dart';
import 'package:track_master/screens/sign_up/components/sign_up_submit_button.dart';
import 'package:track_master/screens/sign_up/components/sign_up_username_field.dart';
import 'package:track_master/utils/spacing.dart';

/// Layout coordinator for the sign-up form section.
/// Composes the four field components and the submit button.
/// Zero logic, zero provider access — purely structural.
class SignUpFormBody extends StatelessWidget {
  const SignUpFormBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SignUpUsernameField(),
        Spacing.y(2.0),
        const SignUpEmailField(),
        Spacing.y(2.0),
        const SignUpPasswordField(),
        Spacing.y(2.0),
        const SignUpConfirmPasswordField(),
        const SignUpSubmitButton(),
      ],
    );
  }
}
