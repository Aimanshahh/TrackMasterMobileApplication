import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/screens/payments/components/header_clipper.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class CustomPlanCard extends StatelessWidget {
  final String title;
  final String price;
  final List<String> features;
  final VoidCallback onDetailsTap;
  final Color color;

  const CustomPlanCard({
    super.key,
    required this.title,
    required this.price,
    required this.features,
    required this.onDetailsTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.all(3.75),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: Spacing.radius(7.5)),
        elevation: 4,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: Spacing.radius(7.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  ClipPath(
                    clipper: HeaderClipper(),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.kPrimary,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                        border: Border(
                          top: BorderSide(
                            color: AppColors.kBorderRed,
                            width: 10,
                          ),
                          right: BorderSide(
                            color: AppColors.kBorderRed,
                            width: 20,
                          ),
                        ),
                      ),
                      height: SizeConfig.h(20.0),
                      child: Center(
                        child: CustomTextWidget(
                          text: title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.kWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -25,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          height: 82,
                          width: 82,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.kPrimary,
                          ),
                        ),
                        Container(
                          height: 72,
                          width: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.kPrimary,
                            border: Border.all(color: AppColors.kWhite, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.kBlack.withValues(alpha: 0.2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Center(
                            child: CustomTextWidget(
                              text: price,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.kWhite,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Spacing.y(5.0),
              ...features.map((feature) => Padding(
                    padding: Spacing.hv(2.5, 0.6),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 9, color: color),
                        Spacing.x(1.0),
                        Expanded(
                          child: CustomTextWidget(
                            text: feature,
                            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  )),
              Spacing.y(5.0),
              Padding(
                padding: Spacing.all(5.0),
                child: ZoomTapWidget(
                  onTap: onDetailsTap,
                  child: Container(
                    height: SizeConfig.h(5.4),
                    width: SizeConfig.w(35.25),
                    decoration: BoxDecoration(
                      color: AppColors.kPrimary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(),
                    ),
                    child: const Center(
                      child: Text(
                        'Ask For Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.kWhite,
                        ),
                      ),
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
