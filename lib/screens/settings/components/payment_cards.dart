import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class PaymentsCard extends StatelessWidget {
  const PaymentsCard({
    super.key,
    required this.title,
    required this.icon,
  });
  final String title;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: Spacing.hv(2.5, 1.875),
      decoration: BoxDecoration(
          color: AppColors.kLighterGreyBorderColor,
          borderRadius: BorderRadius.circular(22)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomTextWidget(
            text: title,
            maxLines: 1,
            style: const TextStyle(
              color: AppColors.kgreydark,
              fontSize: 24,
              fontWeight: FontWeight.w500,
            ),
          ),
          Spacing.x(2.5),
          Expanded(
            child: Image.asset(
              icon,
              height: SizeConfig.h(6.25),
              width: SizeConfig.w(12.5),
            ),
          ),
        ],
      ),
    );
  }
}
