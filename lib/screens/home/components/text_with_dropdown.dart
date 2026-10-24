import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/fuel_rate_provider.dart';
import 'package:track_master/utils/spacing.dart';

class TextWithDropdown extends StatelessWidget {
  const TextWithDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FuelRateProvider>(
      builder: (context, provider, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const CustomTextWidget(text: "Today's fuel rate "),
            Container(
              constraints: const BoxConstraints(maxWidth: 140),
              padding: Spacing.hv(2.0, 0.25),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.kBlack, width: 1),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: provider.selectedRateOption,
                  icon: const Icon(Icons.arrow_drop_down, size: 16),
                  iconSize: 16,
                  style: const TextStyle(color: AppColors.kBlack, fontSize: 12),
                  dropdownColor: AppColors.kWhite,
                  isDense: true,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      provider.setSelectedRateOption(newValue);
                    }
                  },
                  items: <String>['Rate NCT of', 'Option 1', 'Option 2']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
