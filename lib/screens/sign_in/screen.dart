import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/icons.dart';
import 'package:track_master/widgets/button/custom_button.dart';
import 'package:track_master/widgets/button/footer_button.dart';
import 'package:track_master/widgets/text_field/custom_text_field.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/sign_in_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/screens/sign_up/screen.dart';
import 'package:track_master/navigations/nav.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SignInProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: SingleChildScrollView(
        child: Padding(
          padding: Spacing.only(top: 3.0, left: 5.0, right: 5.0),
          child: Column(
            children: <Widget>[
              Container(
                margin: Spacing.only(top: 10.0),
                alignment: Alignment.topCenter,
                child: Image.asset(AppIcons.logo, height: SizeConfig.h(7.5)),
              ),
              Spacing.y(6.0),
              CustomTextWidget(
                text: 'auth.welcome_back'.tr(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: AppColors.kBlack,
                ),
              ),
              CustomTextWidget(
                text: 'auth.sign_in_to_continue'.tr(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                  color: AppColors.kSubtitleColor,
                ),
              ),
              Spacing.y(4.4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextWidget(
                    text: 'auth.email'.tr(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: AppColors.kHintIconColor,
                    ),
                  ),
                  CustomTextField(
                    textEditingController: provider.emailController,
                    hintText: 'auth.enter_email'.tr(),
                    prefixIcon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedMail01,
                      color: AppColors.kHintIconColor,
                      size: 18,
                    ),
                    filledColor: AppColors.kGreyFillColor,
                    hasPrefix: true,
                    noBorder: true,
                    padding: Spacing.only(
                        left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
                  ),
                  Spacing.y(1.25),
                  CustomTextWidget(
                    text: 'auth.password'.tr(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: AppColors.kHintIconColor,
                    ),
                  ),
                  CustomTextField(
                    obscureText: true,
                    textEditingController: provider.passwordController,
                    hintText: 'auth.enter_password'.tr(),
                    prefixIcon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedLock,
                      color: AppColors.kHintIconColor,
                      size: 18,
                    ),
                    filledColor: AppColors.kGreyFillColor,
                    hasPrefix: true,
                    noBorder: true,
                    padding: Spacing.only(
                        left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
                  ),
                  Spacing.y(1.0),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CustomTextWidget(
                      text: 'auth.forgot_password'.tr(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.normal,
                        color: AppColors.kPrimary,
                      ),
                    ),
                  ),
                  FooterButton(
                    buttonText: 'auth.sign_in'.tr(),
                    topPadding: 20,
                    bottomPadding: 20,
                    buttonType: ButtonType.elevated,
                    borderRadius: 100,
                    isLoading: provider.isLoading,
                    onTap: provider.isLoading
                        ? () {}
                        : () {
                            provider.submitForm(context);
                          },
                    btnColor: AppColors.kPrimary,
                    txtColor: AppColors.kWhite,
                  ),
                ],
              ),
              Spacing.y(3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomTextWidget(
                    text: 'auth.dont_have_account'.tr(),
                    style: const TextStyle(color: AppColors.kBlack, fontSize: 13),
                  ),
                  ZoomTapWidget(
                    onTap: () {
                      Nav.to(const SignUpScreen());
                    },
                    child: CustomTextWidget(
                      text: 'auth.sign_up'.tr(),
                      style: const TextStyle(
                          color: AppColors.kPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
