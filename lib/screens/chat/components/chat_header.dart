import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/navigations/nav.dart';

class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ZoomTapWidget(
          onTap: () => Nav.back(),
          child: Container(
            height: SizeConfig.s(11.0),
            width: SizeConfig.s(11.0),
            decoration: BoxDecoration(
              color: AppColors.kWhite,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.kBlack.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.kBlack,
                size: Spacing.font(2.0),
              ),
            ),
          ),
        ),
        Text(
          "chat_screen.title".tr(),
          style: TextStyle(
            color: AppColors.kBlack,
            fontSize: Spacing.font(2.4),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(width: SizeConfig.s(11.0)),
      ],
    );
  }
}
