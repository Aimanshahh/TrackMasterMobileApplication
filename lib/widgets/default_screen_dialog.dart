import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/nav_bar_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/prefs/shared_preference_service.dart';

class DefaultScreenDialog extends StatefulWidget {
  final bool showCancelButton;

  const DefaultScreenDialog({
    super.key,
    this.showCancelButton = true,
  });

  @override
  State<DefaultScreenDialog> createState() => _DefaultScreenDialogState();

  /// Shows the default screen selection dialog.
  static Future<void> show(BuildContext context,
      {bool showCancelButton = true}) async {
    await showDialog(
      context: context,
      barrierDismissible: showCancelButton,
      builder: (context) => WillPopScope(
        onWillPop: () async => showCancelButton,
        child: DefaultScreenDialog(showCancelButton: showCancelButton),
      ),
    );
  }
}

class _DefaultScreenDialogState extends State<DefaultScreenDialog> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load currently selected default screen index from local storage
    _selectedIndex = SharedPreferenceService.instance.getDefaultScreenIndex();
    if (_selectedIndex < 0 || _selectedIndex > 2) {
      _selectedIndex = 0; // Fallback to Home if invalid
    }
  }

  @override
  Widget build(BuildContext context) {
    final navBarProvider = Provider.of<NavBarProvider>(context, listen: false);

    final List<Map<String, dynamic>> options = [
      {
        'index': 0,
        'title': 'default_screen_dialog.home'.tr(),
        'subtitle': 'default_screen_dialog.home_desc'.tr(),
        'icon': Icons.grid_view_rounded,
      },
      {
        'index': 1,
        'title': 'default_screen_dialog.vehicles'.tr(),
        'subtitle': 'default_screen_dialog.vehicles_desc'.tr(),
        'icon': Icons.directions_car_rounded,
      },
      {
        'index': 2,
        'title': 'default_screen_dialog.live_map'.tr(),
        'subtitle': 'default_screen_dialog.live_map_desc'.tr(),
        'icon': Icons.map_rounded,
      },
    ];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 10,
      backgroundColor: AppColors.kWhite,
      child: Padding(
        padding: Spacing.all(5.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Accents
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: AppColors.kHeaderGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Spacing.x(2.0),
                Expanded(
                  child: Text(
                    'default_screen_dialog.title'.tr(),
                    style: TextStyle(
                      fontSize: Spacing.font(2.0),
                      fontWeight: FontWeight.w800,
                      color: AppColors.kBlack,
                    ),
                  ),
                ),
              ],
            ),
            Spacing.y(1.5),
            Text(
              'default_screen_dialog.subtitle'.tr(),
              style: TextStyle(
                fontSize: Spacing.font(1.4),
                color: AppColors.kSubtitleColor,
                height: 1.3,
              ),
            ),
            Spacing.y(3.0),

            // Selection Options
            ...options.map((opt) {
              final int optIndex = opt['index'] as int;
              final bool isSelected = _selectedIndex == optIndex;

              return Padding(
                padding: Spacing.v(0.8),
                child: ZoomTapWidget(
                  onTap: () {
                    setState(() {
                      _selectedIndex = optIndex;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: Spacing.all(3.0),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.kLightRedBg.withValues(alpha: 0.8)
                          : AppColors.kWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.kPrimary
                            : AppColors.kLighterGreyBorderColor,
                        width: isSelected ? 1.8 : 1.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color:
                                    AppColors.kPrimary.withValues(alpha: 0.08),
                                blurRadius: 8,
                                spreadRadius: 1,
                              )
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        // Icon Container
                        Container(
                          padding: Spacing.all(2.5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.kPrimary
                                : AppColors.kGreyFillColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            opt['icon'] as IconData,
                            color:
                                isSelected ? AppColors.kWhite : AppColors.kgrey,
                            size: Spacing.icon(5.5),
                          ),
                        ),
                        Spacing.x(3.5),
                        // Text Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt['title'] as String,
                                style: TextStyle(
                                  fontSize: Spacing.font(1.5),
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? AppColors.kPrimary
                                      : AppColors.kBlack,
                                ),
                              ),
                              Spacing.y(0.4),
                              Text(
                                opt['subtitle'] as String,
                                style: TextStyle(
                                  fontSize: Spacing.font(1.2),
                                  color: isSelected
                                      ? AppColors.kPrimary
                                          .withValues(alpha: 0.8)
                                      : AppColors.kSubtitleColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Radio dot indicator
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.kPrimary
                                  : AppColors.kGrey50,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: AppColors.kPrimary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            Spacing.y(4.0),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.showCancelButton)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.kSubtitleColor,
                      padding: Spacing.hv(4.0, 2.0),
                    ),
                    child: Text(
                      'vehicles.cancel'.tr(),
                      style: TextStyle(
                        fontSize: Spacing.font(1.4),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (widget.showCancelButton) Spacing.x(2.0),
                ZoomTapWidget(
                  onTap: () async {
                    // Update navigation landing index
                    await navBarProvider.updateDefaultIndex(_selectedIndex);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: Container(
                    padding: Spacing.hv(6.0, 2.5),
                    decoration: BoxDecoration(
                      gradient: AppColors.kHeaderGradient,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.kPrimary.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      'default_screen_dialog.save'.tr(),
                      style: TextStyle(
                        color: AppColors.kWhite,
                        fontSize: Spacing.font(1.4),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
