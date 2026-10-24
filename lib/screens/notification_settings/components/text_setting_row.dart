import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class TextSettingRow extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const TextSettingRow({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(6.0),
          vertical: SizeConfig.h(1.8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: Spacing.font(1.9),
                  fontWeight: FontWeight.w600,
                  color: AppColors.kBlack,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
