import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';

class CustomSwitchButton extends StatelessWidget {
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  const CustomSwitchButton({
    super.key,
    this.initialValue = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final switchNotifier = ValueNotifier<bool>(initialValue);

    return ValueListenableBuilder<bool>(
      valueListenable: switchNotifier,
      builder: (context, switchValue, child) {
        return Transform.scale(
          scale: 1,
          child: Switch(
            value: switchValue,
            onChanged: (bool value) {
              switchNotifier.value = value;
              if (onChanged != null) {
                onChanged!(value);
              }
            },
            activeColor: AppColors.kPrimary,
            activeTrackColor: AppColors.kTrackRed,
          ),
        );
      },
    );
  }
}
