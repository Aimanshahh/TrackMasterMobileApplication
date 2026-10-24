import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    // Set a solid, elegant base height of 150.0 for the black container
    final double blackBgHeight = 150.0 + statusBarHeight;
    final double totalHeight = blackBgHeight + 52.0; // half of outer radius 52

    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            height: blackBgHeight,
            color: AppColors.kBlack,
            padding: EdgeInsets.only(
              top: statusBarHeight,
              left: 20.0,
              right: 20.0,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 56.0,
                child: Center(
                  child: CustomTextWidget(
                    text: 'profile.title'.tr(),
                    style: const TextStyle(
                      color: AppColors.kWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 10,
            top: statusBarHeight + 8,
            child: GestureDetector(
              onTap: () => Nav.back(),
              child: SizedBox(
                height: 40.0,
                width: 40.0,
                child: const Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.kWhite,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: blackBgHeight -
                52.0, // center of the 104px outer avatar overlaps the bottom edge
            child: Consumer<ProfileProvider>(
              builder: (context, provider, child) {
                final user = provider.currentUser;
                final email = user != null && user.email.isNotEmpty
                    ? user.email
                    : (provider.emailController.text.isNotEmpty
                        ? provider.emailController.text
                        : 'demo@demo.com');
                final String firstLetter =
                    email.isNotEmpty ? email[0].toUpperCase() : 'U';

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    const CircleAvatar(
                      radius: 52,
                      backgroundColor: AppColors.kWhite,
                    ),
                    Container(
                      width: 92,
                      height: 92,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.kHeaderGradient,
                      ),
                      child: Center(
                        child: Text(
                          firstLetter,
                          style: const TextStyle(
                            color: AppColors.kWhite,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
