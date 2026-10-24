import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text_field/custom_text_field.dart';

class ProfileForm extends StatelessWidget {
  const ProfileForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: Spacing.h(6.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                header: 'profile.full_name'.tr(),
                headerStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.kSubtitleColor,
                ),
                padding: Spacing.only(
                    left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
                textEditingController: provider.nameController,
                readOnly: true,
                hintText: 'profile.enter_name'.tr(),
                prefixIcon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedUser,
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
                header: 'profile.email'.tr(),
                headerStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.kSubtitleColor,
                ),
                padding: Spacing.only(
                    left: 3.75, bottom: 1.8, top: 1.8, right: 3.75),
                textEditingController: provider.emailController,
                hintText: 'profile.enter_email'.tr(),
                readOnly: true,
                prefixIcon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedMail01,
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
            ],
          ),
        );
      },
    );
  }
}
