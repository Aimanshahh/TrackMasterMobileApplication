import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/utils/spacing.dart';

class StartStopButton extends StatelessWidget {
  final VoidCallback? onTap;

  const StartStopButton({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap ?? () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            "assets/icons/vehicle/startstop.png",
            width: SizeConfig.w(15.0),
          ),
          Spacing.y(0.5),
          const CustomTextWidget(
            text: "Locked",
            style: TextStyle(
              color: AppColors.kgrey,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          )
        ],
      ),
    );
  }
}
