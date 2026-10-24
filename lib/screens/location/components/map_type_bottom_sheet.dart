import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/location_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class MapTypeBottomSheet extends StatelessWidget {
  const MapTypeBottomSheet({super.key});

  /// Helper method to display this bottom sheet.
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.kTransparent,
      builder: (context) => const MapTypeBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Each entry:
    //  'type'     → MapType for the option
    //  'is2d'     → marks the 2D flat-camera option
    //  'title'    → display label
    //  'subtitle' → description shown below title
    //  'icon'     → IconData
    // Four map types as requested: Default, 2D, 3D, and Satellite
    final List<Map<String, dynamic>> mapTypes = [
      {
        'key': 'Default',
        'type': MapType.normal,
        'title': 'location.map_default'.tr(),
        'subtitle': 'location.map_default_desc'.tr(),
        'icon': Icons.map_rounded,
      },
      {
        'key': '2D',
        'type': MapType.terrain,
        'title': 'location.map_2d'.tr(),
        'subtitle': 'location.map_2d_desc'.tr(),
        'icon': Icons.square_outlined,
      },
      {
        'key': '3D',
        'type': MapType.normal,
        'title': 'location.map_3d'.tr(),
        'subtitle': 'location.map_3d_desc'.tr(),
        'icon': Icons.view_in_ar_rounded,
      },
      {
        'key': 'Satellite',
        'type': MapType.satellite,
        'title': 'location.map_satellite'.tr(),
        'subtitle': 'location.map_satellite_desc'.tr(),
        'icon': Icons.satellite_alt_rounded,
      },
      {
        'key': 'OSM',
        'type': null,
        'title': 'OpenStreetMap',
        'subtitle': 'Alternate routing (OSRM)',
        'icon': Icons.public_rounded,
      },
    ];

    return Container(
      padding: Spacing.hv(5.0, 3.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radiusOnly(topLeft: 6.0, topRight: 6.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.12),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: SizeConfig.w(12.0),
              height: SizeConfig.h(0.5),
              decoration: BoxDecoration(
                color: AppColors.kgrey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Spacing.y(2.5),

          // Title with Gradient Accent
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
                  'location.select_map_type'.tr(),
                  style: TextStyle(
                    fontSize: Spacing.font(2.0),
                    fontWeight: FontWeight.w800,
                    color: AppColors.kBlack,
                  ),
                ),
              ),
            ],
          ),
          Spacing.y(3.0),

          // Map types grid
          Consumer<LocationProvider>(
            builder: (context, provider, child) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 1.25,
                ),
                itemCount: mapTypes.length,
                itemBuilder: (context, index) {
                  final mapOption = mapTypes[index];
                  final MapType? type = mapOption['type'] as MapType?;
                  final String key = mapOption['key'] as String;

                  // Highlighting check matching selected states
                  bool isSelected = false;
                  final bool isGoogleActive =
                      provider.mapProviderType == MapProviderType.google;
                  if (key == 'Default') {
                    isSelected = isGoogleActive &&
                        provider.mapType == MapType.normal &&
                        provider.is2DMode;
                  } else if (key == '2D') {
                    isSelected = isGoogleActive &&
                        provider.mapType == MapType.terrain &&
                        provider.is2DMode;
                  } else if (key == '3D') {
                    isSelected = isGoogleActive &&
                        provider.mapType == MapType.normal &&
                        !provider.is2DMode;
                  } else if (key == 'Satellite') {
                    isSelected = isGoogleActive &&
                        provider.mapType == MapType.satellite &&
                        provider.is2DMode;
                  } else if (key == 'OSM') {
                    isSelected =
                        provider.mapProviderType == MapProviderType.osm;
                  }

                  return ZoomTapWidget(
                    onTap: () {
                      if (key == 'Default') {
                        provider.set2DMode();
                      } else if (key == '2D') {
                        provider.setMapType(MapType.terrain, is2D: true);
                      } else if (key == '3D') {
                        provider.setMapType(MapType.normal, is2D: false);
                      } else if (key == 'Satellite') {
                        provider.setMapType(MapType.satellite, is2D: true);
                      } else if (key == 'OSM') {
                        provider.setMapProvider(MapProviderType.osm);
                      }
                      // Close bottom sheet after short delay for better UX
                      Future.delayed(const Duration(milliseconds: 150), () {
                        if (context.mounted) {
                          Navigator.pop(context);
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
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
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? AppColors.kPrimary.withValues(alpha: 0.08)
                                : AppColors.kBlack.withValues(alpha: 0.03),
                            blurRadius: 8,
                            spreadRadius: 1,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Padding(
                            padding: Spacing.all(3.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Icon with styled container
                                Container(
                                  padding: Spacing.all(1.8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.kPrimary
                                        : AppColors.kgrey
                                            .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    mapOption['icon'] as IconData,
                                    color: isSelected
                                        ? AppColors.kWhite
                                        : AppColors.kPrimary,
                                    size: Spacing.icon(4.5),
                                  ),
                                ),
                                Spacing.y(1.5),
                                // Title
                                Text(
                                  mapOption['title'] as String,
                                  style: TextStyle(
                                    fontSize: Spacing.font(1.4),
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppColors.kPrimary
                                        : AppColors.kBlack,
                                  ),
                                ),
                                Spacing.y(0.4),
                                // Subtitle
                                Text(
                                  mapOption['subtitle'] as String,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Spacing.font(1.0),
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.kPrimary
                                            .withValues(alpha: 0.8)
                                        : AppColors.kSubtitleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Checkmark badge in corner
                          if (isSelected)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: AppColors.kPrimary,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(4),
                                child: const Icon(
                                  Icons.check,
                                  color: AppColors.kWhite,
                                  size: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          Spacing.y(2.0),
        ],
      ),
    );
  }
}