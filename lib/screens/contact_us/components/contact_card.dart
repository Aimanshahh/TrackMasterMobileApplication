import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final VoidCallback? onTap;

  const ContactCard({
    super.key,
    required this.icon,
    required this.title,
    required this.content,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      margin: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(3.5),
        vertical: SizeConfig.h(0.6),
      ),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.0),
          vertical: SizeConfig.h(1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: SizeConfig.s(10.0),
              width: SizeConfig.s(10.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.kPrimary.withValues(alpha: 0.08),
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: AppColors.kPrimary,
                  size: SizeConfig.s(5.0),
                ),
              ),
            ),
            SizedBox(width: SizeConfig.w(3.5)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextWidget(
                    text: title,
                    type: TextType.body2,
                    style: TextStyle(
                      fontSize: SizeConfig.textMultiplier * 1.25,
                      fontWeight: FontWeight.w400,
                      color: AppColors.kborderGrey,
                    ),
                  ),
                  SizedBox(height: SizeConfig.h(0.4)),
                  CustomTextWidget(
                    text: content,
                    type: TextType.body1,
                    style: TextStyle(
                      fontSize: SizeConfig.textMultiplier * 1.55,
                      fontWeight: FontWeight.w500,
                      color: AppColors.kBlack,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap != null) {
      return ZoomTapWidget(
        onTap: onTap!,
        child: card,
      );
    }
    return card;
  }
}
