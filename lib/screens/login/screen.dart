import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/login/components/login_footer_row.dart';
import 'package:track_master/screens/login/components/login_form_body.dart';
import 'package:track_master/screens/login/components/login_header.dart';
import 'package:track_master/utils/spacing.dart';

/// Login screen — a thin shell that assembles pre-built components.
///
/// Rules enforced:
///  - NO logic of any kind
///  - NO setState
///  - NO inline widget construction (each section is a named component)
///  - All provider access lives inside the child components
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: Spacing.only(top: 3.0, left: 5.0, right: 5.0, bottom: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const LoginHeader(),
                Spacing.y(4.4),
                const LoginFormBody(),
                Spacing.y(3.5),
                const LoginFooterRow(),
                Spacing.y(2.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
