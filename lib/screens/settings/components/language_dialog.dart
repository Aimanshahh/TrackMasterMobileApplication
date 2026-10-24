import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/settings_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/navigations/nav.dart';

class LanguageDialog extends StatelessWidget {
  const LanguageDialog({super.key});
 
  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);

    final languages = [
      {'key': 'English', 'label': 'settings.language_english'.tr()},
      {'key': 'Urdu', 'label': 'settings.language_urdu'.tr()},
      {'key': 'Pashto', 'label': 'settings.language_pashto'.tr()},
      {'key': 'Punjabi', 'label': 'settings.language_punjabi'.tr()},
    ];

    return Dialog(
      backgroundColor: AppColors.kWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(5.0),
          vertical: SizeConfig.h(2.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextWidget(
              text: 'settings.select_language'.tr(),
              type: TextType.h4,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.kBlack,
                fontSize: 18,
              ),
            ),
            SizedBox(height: SizeConfig.h(2.0)),
            Column(
              children: languages.map((langMap) {
                final String langKey = langMap['key']!;
                final String langLabel = langMap['label']!;
                final isSelected = settingsProvider.selectedLanguage == langKey;
                return ZoomTapWidget(
                  onTap: () {
                    settingsProvider.setLanguage(context, langKey);
                    Nav.back();
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: SizeConfig.h(0.5)),
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.w(3.0),
                      vertical: SizeConfig.h(1.2),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.kPrimary.withValues(alpha: 0.08)
                          : AppColors.kTransparent,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.kPrimary
                            : AppColors.kGrey50.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomTextWidget(
                          text: langLabel,
                          type: TextType.body1,
                          style: TextStyle(
                            fontSize: 14,
                            color: isSelected
                                ? AppColors.kPrimary
                                : AppColors.kBlack,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.kPrimary,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
