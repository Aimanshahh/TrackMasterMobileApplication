import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/screens/location/components/drawer_vehicle_tile.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text_field/custom_search_field.dart';
import 'package:track_master/navigations/nav.dart';

class MapDrawer extends StatelessWidget {
  const MapDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: SizeConfig.w(82),
      backgroundColor: AppColors.kWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      elevation: 20,
      child: Consumer<LocationProvider>(
        builder: (context, provider, child) {
          final filtered = provider.filteredVehicles;
          return Column(
            children: [
              // Header
              FadeInWidget(
                delay: 100,
                child: _buildHeader(context),
              ),

              // Search field
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.w(2.5),
                  right: SizeConfig.w(2.5),
                  top: SizeConfig.h(1.2),
                  bottom: SizeConfig.h(0.5),
                ),
                child: CustomSearchBarWidget(
                  controller: provider.searchController,
                  hint: 'Search vehicles...',
                  onChanged: (_) {},
                ),
              ),

              // Count label
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.w(5.0),
                  vertical: SizeConfig.h(0.4),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.kPrimary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Spacing.x(2.0),
                    Text(
                      '${filtered.length} Vehicle${filtered.length != 1 ? "s" : ""}',
                      style: TextStyle(
                        fontSize: Spacing.font(1.45),
                        color: AppColors.kSubtitleColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              Spacing.y(0.5),

              // Vehicle list
              Expanded(
                child: filtered.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).padding.bottom +
                              SizeConfig.h(2),
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final vehicle = filtered[index];
                          final isSelected =
                              provider.selectedVehicle?.id == vehicle.id;
                          return ListFadeSlideAnimation(
                            index: index,
                            delayMultiplier: 70,
                            beginOffset: const Offset(0.12, 0),
                            child: DrawerVehicleTile(
                              vehicle: vehicle,
                              isSelected: isSelected,
                              onTap: () {
                                provider.selectVehicle(vehicle);
                                Nav.back(); // close drawer
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + SizeConfig.h(2.0),
        bottom: SizeConfig.h(2.5),
        left: SizeConfig.w(4.5),
        right: SizeConfig.w(4.5),
      ),
      decoration: const BoxDecoration(
        gradient: AppColors.kHeaderGradient,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          // Icon bubble
          Container(
            padding: Spacing.all(2.2),
            decoration: BoxDecoration(
              color: AppColors.kWhite.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.directions_car_filled_rounded,
              color: AppColors.kWhite,
              size: Spacing.font(2.4),
            ),
          ),
          Spacing.x(3.2),
          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vehicles',
                  style: TextStyle(
                    color: AppColors.kWhite,
                    fontSize: Spacing.font(2.1),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
                Text(
                  'Tap to track on map',
                  style: TextStyle(
                    color: AppColors.kWhite.withValues(alpha: 0.78),
                    fontSize: Spacing.font(1.25),
                  ),
                ),
              ],
            ),
          ),
          // Close button
          GestureDetector(
            onTap: () => Nav.back(),
            child: Container(
              padding: Spacing.all(1.8),
              decoration: BoxDecoration(
                color: AppColors.kWhite.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                color: AppColors.kWhite,
                size: Spacing.font(2.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 48,
            color: AppColors.kGrey50,
          ),
          Spacing.y(1.5),
          Text(
            'No vehicles found',
            style: TextStyle(
              color: AppColors.kborderGrey,
              fontSize: Spacing.font(1.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          Spacing.y(0.6),
          Text(
            'Try a different search',
            style: TextStyle(
              color: AppColors.kGrey50,
              fontSize: Spacing.font(1.3),
            ),
          ),
        ],
      ),
    );
  }
}
