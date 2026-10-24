import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/utils/spacing.dart';

class ProfileInfo extends StatelessWidget {
  const ProfileInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        final user = provider.currentUser;
        final name = user != null && user.data.customerName.isNotEmpty
            ? user.data.customerName
            : (provider.nameController.text.isNotEmpty ? provider.nameController.text : 'settings.fleet_manager'.tr());
        final email = user != null && user.email.isNotEmpty
            ? user.email
            : (provider.emailController.text.isNotEmpty ? provider.emailController.text : 'demo@demo.com');

        return Column(
          children: [
            CustomTextWidget(
              text: name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.kBlack,
              ),
            ),
            Spacing.y(0.5),
            CustomTextWidget(
              text: email,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: AppColors.kborderGrey,
              ),
            ),
          ],
        );
      },
    );
  }
}
