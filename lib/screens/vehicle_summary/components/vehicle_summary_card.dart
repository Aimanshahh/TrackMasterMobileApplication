import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/spacing.dart';

class VehicleSummaryCard extends StatelessWidget {
  final String icon;
  final String primaryText;
  final String secondaryText;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
  final bool isLarge;

  const VehicleSummaryCard({
    super.key,
    required this.icon,
    required this.primaryText,
    required this.secondaryText,
    required this.backgroundColor,
    this.iconColor = AppColors.kWhite,
    this.textColor = AppColors.kWhite,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.only(left: 0.0, right: 1.25, top: 1.25, bottom: 0.5),
      child: Container(
        padding: isLarge ? Spacing.all(1.5) : Spacing.all(2.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: Spacing.radius(2.5),
          boxShadow: backgroundColor == AppColors.kWhite
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: isLarge
            ? Stack(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: CustomTextWidget(
                            text: primaryText,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textColor.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                        Spacing.y(0.5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: CustomTextWidget(
                            text: secondaryText,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Image.asset(
                      icon,
                      color: iconColor,
                      height: 40,
                      width: 40,
                    ),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: Image.asset(
                      icon,
                      color: iconColor,
                      height: 30,
                      width: 30,
                    ),
                  ),
                  Spacing.x(1.25),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: CustomTextWidget(
                              text: primaryText,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ),
                          Spacing.y(0.5),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: CustomTextWidget(
                              text: secondaryText,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: textColor.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
