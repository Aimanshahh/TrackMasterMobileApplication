import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class SettingsListtile extends StatelessWidget {
  final String icon;
  final String title;
  final Widget trailing;
  final Widget extendedWidget;
  final bool isTitle;
  final bool isExtended;
  const SettingsListtile({
    super.key,
    required this.icon,
    required this.title,
    this.isTitle = true,
    required this.trailing,
    this.isExtended = false,
    this.extendedWidget = const Text(""),
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Image.asset(
          icon,
          height: SizeConfig.h(3.5),
          width: SizeConfig.w(7.0),
          color: AppColors.kPrimary,
        ),
        title: isExtended
            ? Row(
                children: [
                  CustomTextWidget(
                    text: title,
                    maxLines: 1,
                    textScaleFactor: 0.9,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                  ),
                  Spacing.x(0.625),
                  extendedWidget,
                ],
              )
            : CustomTextWidget(
                text: title,
                maxLines: 1,
                textScaleFactor: 0.9,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
        trailing: trailing);
  }
}
