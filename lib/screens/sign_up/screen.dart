import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/sign_up/components/sign_up_footer_row.dart';
import 'package:track_master/screens/sign_up/components/sign_up_form_body.dart';
import 'package:track_master/screens/sign_up/components/sign_up_header.dart';
import 'package:track_master/utils/spacing.dart';

/// Sign-up screen — a thin shell that assembles pre-built components.
///
/// Rules enforced:
///  - NO logic of any kind
///  - NO setState
///  - NO inline widget construction
///  - All provider access lives inside child components only
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: Spacing.only(
                top: 3.0, left: 5.0, right: 5.0, bottom: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SignUpHeader(),
                Spacing.y(2.5),
                const SignUpFormBody(),
                Spacing.y(3.5),
                const SignUpFooterRow(),
                Spacing.y(2.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
