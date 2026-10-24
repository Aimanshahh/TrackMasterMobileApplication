import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/profile_provider.dart';
import 'package:track_master/screens/profile/components/profile_header.dart';
import 'package:track_master/screens/profile/components/profile_info.dart';
import 'package:track_master/screens/profile/components/profile_form.dart';
import 'package:track_master/utils/spacing.dart';

/// Screen where users can view and edit their profile details.
/// 
/// Strictly composed of sub-components to follow rule constraints.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });

    return Scaffold(
      backgroundColor: AppColors.kWhite,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const ProfileHeader(),
            Spacing.y(1.5),
            const ProfileInfo(),
            Spacing.y(4.0),
            const ProfileForm(),
            Spacing.y(4.0),
          ],
        ),
      ),
    );
  }
}
