import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/auth_provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/widgets/button/custom_button.dart';
import 'package:track_master/navigations/nav.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final bool isLoading = authProvider.isLoggingOut;

        return Dialog(
          backgroundColor: AppColors.kWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.w(6.0),
              vertical: SizeConfig.h(3.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: SizeConfig.s(14.0),
                  width: SizeConfig.s(14.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.kRed.withValues(alpha: 0.08),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.logout_rounded,
                      color: AppColors.kRed,
                      size: 28,
                    ),
                  ),
                ),
                SizedBox(height: SizeConfig.h(2.0)),
                CustomTextWidget(
                  text: 'logout_dialog.title'.tr(),
                  type: TextType.h4,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.kBlack,
                  ),
                ),
                SizedBox(height: SizeConfig.h(1.0)),
                CustomTextWidget(
                  text: 'logout_dialog.message'.tr(),
                  type: TextType.body2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.kborderGrey,
                  ),
                ),
                SizedBox(height: SizeConfig.h(3.0)),
                Row(
                  children: [
                    Expanded(
                      child: CustomButtonWidget(
                        onTap: () {
                          Nav.back();
                        },
                        disabled: isLoading,
                        type: ButtonType.outline,
                        borderColor: AppColors.kborderGrey.withValues(alpha: 0.5),
                        backgroundColor: AppColors.kWhite,
                        height: 42.0,
                        text: CustomTextWidget(
                          text: 'logout_dialog.cancel'.tr(),
                          type: TextType.body1,
                          style: const TextStyle(
                            color: AppColors.kBlack,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: SizeConfig.w(3.0)),
                    Expanded(
                      child: ZoomTapWidget(
                        onTap: isLoading
                            ? null
                            : () async {
                                await authProvider.logout();
                              },
                        child: Container(
                          height: 42.0,
                          decoration: BoxDecoration(
                            gradient: AppColors.kHeaderGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.kPrimary.withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.kWhite,
                                    ),
                                  )
                                : CustomTextWidget(
                                    text: 'logout_dialog.confirm'.tr(),
                                    type: TextType.body1,
                                    style: TextStyle(
                                      color: AppColors.kWhite,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
