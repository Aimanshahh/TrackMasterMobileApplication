import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class ChatCard extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const ChatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: onTap,
      child: Card(
        color: AppColors.kWhite,
        shape: RoundedRectangleBorder(
          borderRadius: Spacing.radius(3.0),
        ),
        elevation: 4.0,
        child: Padding(
          padding: Spacing.all(4.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Image.asset(
                icon,
                height: SizeConfig.h(10.0),
                width: SizeConfig.w(20.0),
              ),
              Spacing.y(2.0),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Spacing.font(2.25),
                      fontWeight: FontWeight.bold,
                      color: AppColors.kBlack,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
