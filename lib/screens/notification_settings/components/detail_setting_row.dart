import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/notification_settings/components/custom_settings_switch.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class DetailSettingRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String detailLabel;
  final String detailValue;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onDetailTap;

  const DetailSettingRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.detailLabel,
    required this.detailValue,
    required this.value,
    required this.onChanged,
    this.onDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(6.0),
            vertical: SizeConfig.h(1.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: Spacing.font(1.9),
                        fontWeight: FontWeight.w600,
                        color: AppColors.kBlack,
                      ),
                    ),
                    Spacing.y(0.4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: Spacing.font(1.3),
                        color: AppColors.kborderGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              CustomSettingsSwitch(
                value: value,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
        if (value)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SizeConfig.w(9.0),
              vertical: SizeConfig.h(1.0),
            ),
            child: Row(
              children: [
                Text(
                  detailLabel,
                  style: TextStyle(
                    fontSize: Spacing.font(1.6),
                    color: AppColors.kBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                ZoomTapWidget(
                  onTap: onDetailTap ?? () {},
                  child: Container(
                    padding: Spacing.hv(4.0, 0.8),
                    decoration: BoxDecoration(
                      color: AppColors.klightGrey,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      detailValue,
                      style: TextStyle(
                        fontSize: Spacing.font(1.6),
                        color: AppColors.kBlack,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Spacing.x(10.0),
              ],
            ),
          ),
        Spacing.y(1.0),
      ],
    );
  }
}
