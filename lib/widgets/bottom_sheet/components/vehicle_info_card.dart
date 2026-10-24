import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';

class VehicleInfoCard extends StatelessWidget {
  final Widget imageWidget;
  final String title;
  final String value;
  const VehicleInfoCard({
    super.key,
    required this.imageWidget,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        imageWidget,
        const SizedBox(
          width: 5,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextWidget(
              text: value,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.kBlack,
                  fontWeight: FontWeight.w600),
            ),
            CustomTextWidget(
              text: title,
              style: TextStyle(
                  fontSize: 10,
                  color: AppColors.kBlack.withValues(alpha: 0.3),
                  fontWeight: FontWeight.w600),
            )
          ],
        )
      ],
    );
  }
}
