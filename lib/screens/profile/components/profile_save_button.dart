import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/button/custom_button.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class ProfileSaveButton extends StatelessWidget {
  const ProfileSaveButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        return CustomButtonWidget(
          borderRadius: 100,
          width: SizeConfig.w(65.0),
          backgroundColor: AppColors.kPrimary,
          loading: provider.isLoading,
          onTap: () {
            provider.saveProfile(context);
          },
          text: CustomTextWidget(
            text: 'profile.save'.tr(),
            style: const TextStyle(
              color: AppColors.kWhite,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}
