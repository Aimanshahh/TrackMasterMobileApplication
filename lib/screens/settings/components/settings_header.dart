import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/profile/screen.dart';

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchProfileData();
    });

    return GestureDetector(
      onTap: () {
        Nav.to(const ProfileScreen());
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.5),
          vertical: SizeConfig.h(1.2),
        ),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.kGrey50.withValues(alpha: .2)),
          boxShadow: [
            BoxShadow(
              color: AppColors.kBlack.withValues(alpha: 0.02),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(4.0),
            vertical: SizeConfig.h(2.0),
          ),
          child: Consumer<ProfileProvider>(
            builder: (context, provider, child) {
              final user = provider.currentUser;
              final String name =
                  user != null && user.data.customerName.isNotEmpty
                      ? user.data.customerName
                      : 'settings.fleet_manager'.tr();
              final String email = user != null && user.email.isNotEmpty
                  ? user.email
                  : (provider.emailController.text.isNotEmpty
                      ? provider.emailController.text
                      : 'demo@demo.com');
              final String firstLetter =
                  name.isNotEmpty ? name[0].toUpperCase() : 'F';

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Circular letter badge with premium border ring
                  Container(
                    width: SizeConfig.s(14.0),
                    height: SizeConfig.s(14.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.kPrimary.withValues(alpha: 0.12),
                        width: 2.5,
                      ),
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.kHeaderGradient,
                      ),
                      child: Center(
                        child: Text(
                          firstLetter,
                          style: TextStyle(
                            color: AppColors.kWhite,
                            fontSize: Spacing.font(2.8),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: SizeConfig.w(4.0)),
                  // User Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextWidget(
                          text: name,
                          type: TextType.h4,
                          style: TextStyle(
                            fontSize: SizeConfig.textMultiplier * 2.0,
                            fontWeight: FontWeight.bold,
                            color: AppColors.kBlack,
                          ),
                        ),
                        SizedBox(height: SizeConfig.h(0.4)),
                        CustomTextWidget(
                          text: email,
                          type: TextType.body2,
                          style: TextStyle(
                            fontSize: SizeConfig.textMultiplier * 1.5,
                            color: AppColors.kborderGrey,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Edit Profile arrow icon indicator
                  Container(
                    padding: Spacing.all(1.5),
                    decoration: const BoxDecoration(
                      color: AppColors.kGreyFillColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.kborderGrey,
                      size: SizeConfig.s(3.2),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
