import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/button/custom_button.dart';
import 'package:track_master/widgets/text_field/custom_text_field.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class ChangePasswordDialog extends StatelessWidget {
  const ChangePasswordDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: AppColors.kWhite,
      child: Consumer<ProfileProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: Spacing.all(4.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CustomTextWidget(
                    text: 'profile.change_password'.tr(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.kBlack,
                    ),
                  ),
                ),
                Spacing.y(3.0),
                CustomTextField(
                  header: 'profile.new_password'.tr(),
                  headerStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.kSubtitleColor,
                  ),
                  padding: Spacing.only(
                      left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
                  textEditingController: provider.passwordController,
                  hintText: 'profile.enter_new_password'.tr(),
                  obscureText: true,
                  prefixIcon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedLock,
                    color: AppColors.kHintIconColor,
                    size: 20,
                  ),
                  noBorder: true,
                  filledColor: AppColors.klightGrey,
                  hasPrefix: true,
                  borderRadius: 12,
                  style: const TextStyle(
                    color: AppColors.kSubtitleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Spacing.y(2.0),
                CustomTextField(
                  header: 'profile.confirm_password'.tr(),
                  headerStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.kSubtitleColor,
                  ),
                  padding: Spacing.only(
                      left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
                  textEditingController: provider.confirmPasswordController,
                  hintText: 'profile.confirm_new_password'.tr(),
                  obscureText: true,
                  prefixIcon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedLock,
                    color: AppColors.kHintIconColor,
                    size: 20,
                  ),
                  noBorder: true,
                  filledColor: AppColors.klightGrey,
                  hasPrefix: true,
                  borderRadius: 12,
                  style: const TextStyle(
                    color: AppColors.kSubtitleColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Spacing.y(4.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CustomButtonWidget(
                      type: ButtonType.text,
                      size: ButtonSize.sm,
                      onTap: () {
                        provider.passwordController.clear();
                        provider.confirmPasswordController.clear();
                        Navigator.of(context).pop();
                      },
                      text: CustomTextWidget(
                        text: 'vehicles.cancel'.tr(),
                        style: const TextStyle(
                          color: AppColors.kSubtitleColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Spacing.x(2.0),
                    CustomButtonWidget(
                      type: ButtonType.elevated,
                      size: ButtonSize.sm,
                      backgroundColor: AppColors.kPrimary,
                      loading: provider.isLoading,
                      onTap: () {
                        provider.changePassword(context);
                      },
                      text: CustomTextWidget(
                        text: 'profile.change'.tr(),
                        style: const TextStyle(
                          color: AppColors.kWhite,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
