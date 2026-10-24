import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class RegisterComplaintHeader extends StatelessWidget {
  const RegisterComplaintHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.hv(1.0, 1.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'complaint.subtitle'.tr(),
            style: TextStyle(
              fontSize: Spacing.font(1.5),
              fontWeight: FontWeight.w400,
              color: AppColors.kSubtitleColor,
            ),
          ),
          Spacing.y(1.5),
        ],
      ),
    );
  }
}
