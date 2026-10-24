import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';

class CustomSettingsSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const CustomSettingsSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ZoomTapWidget(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: SizeConfig.w(13.0),
        height: SizeConfig.h(3.2),
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(0.8),
          vertical: SizeConfig.h(0.4),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: value ? AppColors.kPrimary : AppColors.kLighterGreyBorderColor,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: SizeConfig.s(4.5),
            height: SizeConfig.s(4.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.kWhite,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 1,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
