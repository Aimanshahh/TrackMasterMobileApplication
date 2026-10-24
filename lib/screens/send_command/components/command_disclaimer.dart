import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

class CommandDisclaimer extends StatelessWidget {
  const CommandDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.hv(6.0, 0),
      child: Text(
        "send_command.disclaimer".tr(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.kgrey,
          fontSize: Spacing.font(1.4),
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
      ),
    );
  }
}
