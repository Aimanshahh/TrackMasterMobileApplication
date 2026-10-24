import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';

class FuelInfoCard extends StatelessWidget {
  final Widget imageIcon;
  final String title;
  final String value;

  const FuelInfoCard({
    super.key,
    required this.imageIcon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: imageIcon,
              ),
              const SizedBox(width: 5),
              CustomTextWidget(
                text: title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          CustomTextWidget(
            text: value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.kBlack.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
