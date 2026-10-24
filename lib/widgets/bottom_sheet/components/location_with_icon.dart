import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';

class LocationWithIcon extends StatelessWidget {
  const LocationWithIcon({
    super.key,
    required this.sized,
  });

  final Size sized;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          "assets/icons/logos/pin.png",
          height: 20,
          width: 20,
          color: AppColors.kPrimary,
        ),
        const SizedBox(
          width: 5,
        ),
        const FittedBox(
          child: CustomTextWidget(
            text: "Sargodha GPO, Punjab, 40311. CHAK 297/HR, 62024, Bahawal Nagar",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.kBlack,
            ),
          ),
        ),
      ],
    );
  }
}
