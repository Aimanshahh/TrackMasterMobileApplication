import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';

class CustomDropdownButton extends StatelessWidget {
  final List<String> items;
  final String initialValue;

  const CustomDropdownButton({
    super.key,
    required this.items,
    this.initialValue = '',
  });

  @override
  Widget build(BuildContext context) {
    final selectedItemNotifier = ValueNotifier<String>(
      initialValue.isNotEmpty ? initialValue : items[0]
    );

    return ValueListenableBuilder<String>(
      valueListenable: selectedItemNotifier,
      builder: (context, selectedItem, child) {
        return Container(
          constraints: const BoxConstraints(maxWidth: 140),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.kLighterGreyBorderColor, width: 1),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedItem,
              icon: const Icon(Icons.arrow_drop_down, size: 16),
              iconSize: 16,
              style: const TextStyle(color: AppColors.kBlack, fontSize: 12),
              dropdownColor: AppColors.kWhite,
              isDense: true,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  selectedItemNotifier.value = newValue;
                }
              },
              items: items.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
