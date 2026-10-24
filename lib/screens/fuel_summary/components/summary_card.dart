import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class SummaryCard extends StatelessWidget {
  final String icon;
  final double value;
  final String description;
  final bool isToday;

  const SummaryCard({
    super.key,
    required this.icon,
    required this.value,
    required this.description,
    this.isToday = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.only(left: 1.0, right: 1.0, top: 0.6, bottom: 0.6),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: Spacing.radius(5.0)),
        elevation: 2.0,
        color: AppColors.kWhite,
        child: Container(
          width: SizeConfig.w(28.0),
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(2.0),
            vertical: SizeConfig.h(1.0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: SizeConfig.w(18.0),
                    height: SizeConfig.w(18.0),
                    child: CircularProgressIndicator(
                      value: value / 100,
                      strokeWidth: 2,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.kPrimary),
                      backgroundColor: AppColors.kbackground,
                    ),
                  ),
                  isToday
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              icon,
                              width: SizeConfig.s(4.5),
                              height: SizeConfig.s(4.5),
                              color: AppColors.kPrimary,
                            ),
                            Spacing.y(0.2),
                            CustomTextWidget(
                              text: value.toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.kRed,
                              ),
                            ),
                          ],
                        )
                      : Image.asset(
                          icon,
                          width: SizeConfig.s(5.5),
                          height: SizeConfig.s(5.5),
                          color: AppColors.kPrimary,
                        ),
                ],
              ),
              Spacing.y(0.8),
              // Use a FittedBox to guarantee that description fits inside the card on smaller screens
              SizedBox(
                height: SizeConfig.h(3.8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CustomTextWidget(
                    text: description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.kgrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
