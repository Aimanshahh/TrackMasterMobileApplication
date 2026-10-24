import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/spacing.dart';

/// The screen title and actions header.
///
/// Follows strict architecture rules:
///   - Isolated search bar visibility toggle using setState
///   - Taps delegate to the provider search controller directly
///   - Pure visual representation using Spacing and SizeConfig
class VehiclesHeader extends StatelessWidget {
  const VehiclesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VehiclesProvider>(
      builder: (context, provider, child) {
        final bool isSearching = provider.isSearching;

        return Padding(
          padding: Spacing.hv(4.0, 2.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!isSearching)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'vehicles.title'.tr(),
                            style: TextStyle(
                              color: AppColors.kBlack,
                              fontSize: Spacing.font(3.0),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'vehicles.subtitle'.tr(),
                            style: TextStyle(
                              color: AppColors.kSubtitleColor,
                              fontSize: Spacing.font(1.5),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Expanded(
                      child: Container(
                        padding: Spacing.h(3.0),
                        decoration: BoxDecoration(
                          color: AppColors.kWhite,
                          borderRadius: Spacing.radius(3.0),
                          border: Border.all(
                            color: AppColors.kLighterGreyBorderColor,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.kBlack.withValues(alpha: 0.02),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: provider.searchController,
                          autofocus: true,
                          textAlignVertical: TextAlignVertical.center,
                          style: TextStyle(
                            color: AppColors.kBlack,
                            fontSize: Spacing.font(1.6),
                          ),
                          decoration: InputDecoration(
                            hintText: 'vehicles.search_hint'.tr(),
                            border: InputBorder.none,
                            contentPadding: Spacing.v(1.0),
                            hintStyle: TextStyle(
                              color: AppColors.kSubtitleColor,
                              fontSize: Spacing.font(1.6),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: AppColors.kborderGrey,
                                size: Spacing.icon(4.5),
                              ),
                              onPressed: () {
                                provider.searchController.clear();
                                provider.setIsSearching(false);
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (!isSearching) ...[
                    Spacing.x(2.0),
                    Row(
                      children: [
                        // Search toggle button
                        ZoomTapWidget(
                          onTap: () => provider.setIsSearching(true),
                          child: Container(
                            padding: Spacing.all(2.5),
                            decoration: BoxDecoration(
                              color: AppColors.kWhite,
                              borderRadius: Spacing.radius(3.0),
                              border: Border.all(
                                color: AppColors.kLighterGreyBorderColor
                                    .withValues(alpha: 0.6),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.kBlack.withValues(alpha: 0.02),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.search_rounded,
                              color: AppColors.kBlack,
                              size: Spacing.icon(5.5),
                            ),
                          ),
                        ),
                        Spacing.x(2.0),
                        // Filter dropdown button
                        PopupMenuButton<String>(
                          offset: const Offset(0, 45),
                          color: AppColors.kWhite,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                              borderRadius: Spacing.radius(3.0)),
                          onSelected: (String value) {
                            provider.setStatusFilter(value);
                          },
                          itemBuilder: (BuildContext context) {
                            final List<String> filterKeys = [
                              'All Vehicles',
                              'Running',
                              'Idle',
                              'Stopped',
                              'Online',
                              'Offline',
                            ];
                            final List<String> filterLabels = [
                              'vehicles.filter_all'.tr(),
                              'vehicles.filter_running'.tr(),
                              'vehicles.filter_idle'.tr(),
                              'vehicles.filter_stopped'.tr(),
                              'vehicles.filter_online'.tr(),
                              'vehicles.filter_offline'.tr(),
                            ];
                            return List.generate(filterKeys.length, (i) {
                              final String choiceKey = filterKeys[i];
                              final String choiceLabel = filterLabels[i];
                              final bool isSelected = (choiceKey == 'All Vehicles' &&
                                      provider.statusFilter == null) ||
                                  (provider.statusFilter == choiceKey);
                              return PopupMenuItem<String>(
                                value: choiceKey,
                                child: Row(
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_off_rounded,
                                      color: isSelected
                                          ? AppColors.kPrimary
                                          : AppColors.kborderGrey,
                                      size: Spacing.icon(4.5),
                                    ),
                                    Spacing.x(2.0),
                                    Text(
                                      choiceLabel,
                                      style: TextStyle(
                                        fontSize: Spacing.font(1.5),
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: AppColors.kBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList();
                          },
                          child: Container(
                            padding: Spacing.all(2.5),
                            decoration: BoxDecoration(
                              color: AppColors.kWhite,
                              borderRadius: Spacing.radius(3.0),
                              border: Border.all(
                                color: AppColors.kLighterGreyBorderColor
                                    .withValues(alpha: 0.6),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.kBlack.withValues(alpha: 0.02),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              color: AppColors.kBlack,
                              size: Spacing.icon(5.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
