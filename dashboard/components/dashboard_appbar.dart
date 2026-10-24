import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/notifications/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class DashboardAppbar extends StatelessWidget implements PreferredSizeWidget {
  final double appBarHeight = 100.0;

  const DashboardAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.kTransparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: SizeConfig.h(11.0),
      automaticallyImplyLeading: false,
      systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.kWhite),
      title: Padding(
        padding: Spacing.hv(1.0, 0.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundImage: NetworkImage(
                      'https://res.cloudinary.com/demo/image/facebook/s--ZuJGmG2B--/65646572251'),
                ),
                Spacing.x(2.5),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextWidget(
                      text: "Hello",
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.kBlack,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                    CustomTextWidget(
                      text: "Mrs Smith",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.kHintIconColor,
                        // fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ZoomTapWidget(
              onTap: () {
                Nav.to(const NotificationsScreen());
              },
              child: Container(
                height: SizeConfig.h(5.5),
                width: SizeConfig.w(11.0),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kBlack.withValues(alpha: 0.06),
                      spreadRadius: 2,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedNotification01,
                      color: AppColors.kBlack,
                      size: 19,
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        height: 7,
                        width: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.kRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(appBarHeight);
}
