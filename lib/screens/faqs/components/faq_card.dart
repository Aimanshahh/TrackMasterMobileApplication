import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/settings_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class FaqCard extends StatelessWidget {
  final int index;
  final String question;
  final String answer;

  const FaqCard({
    super.key,
    required this.index,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SettingsProvider>(context);
    final isExpanded = provider.expandedFaqIndex == index;

    return ZoomTapWidget(
      onTap: () => provider.toggleFaq(index),
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.5),
          vertical: SizeConfig.h(0.6),
        ),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(4.0),
            vertical: SizeConfig.h(1.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CustomTextWidget(
                      text: question,
                      type: TextType.body1,
                      style: TextStyle(
                        fontSize: SizeConfig.textMultiplier * 1.7,
                        fontWeight: FontWeight.w600,
                        color: AppColors.kBlack,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.kPrimary,
                    size: SizeConfig.s(6.0),
                  ),
                ],
              ),
              if (isExpanded) ...[
                SizedBox(height: SizeConfig.h(1.0)),
                const Divider(color: AppColors.kLightGreyBorder),
                SizedBox(height: SizeConfig.h(0.8)),
                CustomTextWidget(
                  text: answer,
                  type: TextType.body2,
                  style: TextStyle(
                    fontSize: SizeConfig.textMultiplier * 1.5,
                    color: AppColors.kSubtitleColor,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
