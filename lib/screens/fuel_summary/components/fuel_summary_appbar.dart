import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class FuelSummaryAppbar extends StatelessWidget implements PreferredSizeWidget {
  final double height;

  const FuelSummaryAppbar({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: Size.fromHeight(height),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.kHeaderGradient,
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: SizeConfig.w(16.0),
              child: Row(
                children: [
                  // Back button
                  ZoomTapWidget(
                    onTap: () => Nav.back(),
                    child: Padding(
                      padding: Spacing.all(2.0),
                      child: Icon(
                        Icons.arrow_back_outlined,
                        color: AppColors.kWhite,
                        size: Spacing.font(2.2),
                      ),
                    ),
                  ),
                  // Title (centered)
                  Expanded(
                    child: Center(
                      child: CustomTextWidget(
                        text: "fuel_summary.title".tr(),
                        style: TextStyle(
                          color: AppColors.kWhite,
                          fontSize: Spacing.font(2.2),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  // Spacer to balance the back button
                  SizedBox(width: SizeConfig.w(12.0)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}
