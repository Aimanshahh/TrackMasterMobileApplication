import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/slide_in_from_bottom_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:shimmer/shimmer.dart';

/// Replaces the old progressive bars with the exact mirror UI containing:
///   - Circular badges
///   - Animated progress bars with circular thumbs/dots at the end
///   - Value and status colors matching the screenshot
class FleetStatusBarChart extends StatelessWidget {
  const FleetStatusBarChart({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLoading = context.watch<VehiclesProvider>().isLoading;
    if (isLoading) {
      return const _ShimmerFleetStatusBarChart();
    }
    return Selector<VehiclesProvider, DeviceStatusSummary>(
      selector: (_, p) => p.statusSummary,
      builder: (context, summary, _) {
        final int total = summary.total > 0 ? summary.total : 0;
        final double totalDiv = total > 0 ? total.toDouble() : 1.0;

        final List<_BarData> bars = [
          _BarData(
            label: 'vehicles.running'.tr(),
            count: summary.running,
            fraction: summary.running / totalDiv,
            color: AppColors.klightGreenColor,
            icon: Icons.directions_car_rounded,
          ),
          _BarData(
            label: 'vehicles.idle'.tr(),
            count: summary.idle,
            fraction: summary.idle / totalDiv,
            color: AppColors.korangelight,
            icon: Icons.pause_rounded,
          ),
          _BarData(
            label: 'vehicles.parked'.tr(),
            count: summary.stopped,
            fraction: summary.stopped / totalDiv,
            color: AppColors.kParkedColor,
            icon: Icons.local_parking_rounded,
          ),
          _BarData(
            label: 'vehicles.no_signal'.tr(),
            count: summary.noData,
            fraction: summary.noData / totalDiv,
            color: AppColors.kgrey,
            icon: Icons.satellite_alt_rounded,
          ),
        ];

        return RepaintBoundary(
          child: SlideInFromBottomAnimation(
            delay: 100,
            duration: const Duration(milliseconds: 450),
            child: Container(
              width: double.infinity,
              padding: Spacing.all(4.5),
              decoration: BoxDecoration(
                color: AppColors.kWhite,
                borderRadius: Spacing.radius(4.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.kBlack.withValues(alpha: 0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
                border: Border.all(
                  color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.4),
                  width: 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'home.fleet_breakdown'.tr(),
                        style: TextStyle(
                          color: AppColors.kBlack,
                          fontSize: Spacing.font(2.0),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: Spacing.hv(2.5, 0.8),
                        decoration: BoxDecoration(
                          color: AppColors.kLightRedBg,
                          borderRadius: Spacing.radius(5.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.directions_car_filled_rounded,
                              color: AppColors.kPrimary,
                              size: Spacing.icon(3.5),
                            ),
                            Spacing.x(1.5),
                            Text(
                              '$total ' + 'home.total'.tr(),
                              style: TextStyle(
                                color: AppColors.kPrimary,
                                fontSize: Spacing.font(1.4),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Spacing.y(3.5),

                  // Status Bar Rows
                  ...bars.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final bar = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: idx < bars.length - 1
                            ? SizeConfig.h(2.2)
                            : 0,
                      ),
                      child: _AnimatedBar(data: bar),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Bar Data Class ──────────────────────────────────────────────────────────

class _BarData {
  final String label;
  final int count;
  final double fraction;
  final Color color;
  final IconData icon;

  const _BarData({
    required this.label,
    required this.count,
    required this.fraction,
    required this.color,
    required this.icon,
  });
}

// ─── Single Animated Bar Row ──────────────────────────────────────────────────

class _AnimatedBar extends StatelessWidget {
  final _BarData data;

  const _AnimatedBar({required this.data});

  @override
  Widget build(BuildContext context) {
    final double percentageVal = (data.fraction * 100).clamp(0.0, 100.0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left Circle Icon
        Container(
          padding: Spacing.all(2.0),
          decoration: BoxDecoration(
            color: data.color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            data.icon,
            color: data.color,
            size: Spacing.icon(4.5),
          ),
        ),
        Spacing.x(3.0),

        // Right details area
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Label & percentages line
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    data.label,
                    style: TextStyle(
                      color: AppColors.kSubtitleColor,
                      fontSize: Spacing.font(1.6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${data.count}',
                        style: TextStyle(
                          color: AppColors.kBlack,
                          fontSize: Spacing.font(1.6),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Spacing.x(3.0),
                      Text(
                        '${percentageVal.toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: data.color,
                          fontSize: Spacing.font(1.5),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Spacing.y(1.2),

              // Animated slider bar with dot
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: data.fraction),
                duration: const Duration(milliseconds: 750),
                curve: Curves.easeOutCubic,
                builder: (context, val, _) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final double maxW = constraints.maxWidth;
                      final double activeW = maxW * val;
                      final double thumbSize = Spacing.icon(2.2);

                      // Center the thumb at the end of the active width, clamping inside the track
                      final double thumbLeft = (activeW - thumbSize / 2).clamp(0.0, maxW - thumbSize);

                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.centerLeft,
                        children: [
                          // Background Line
                          Container(
                            width: maxW,
                            height: SizeConfig.h(0.6),
                            decoration: BoxDecoration(
                              color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.6),
                              borderRadius: Spacing.radius(1.0),
                            ),
                          ),
                          // Active Line
                          Container(
                            width: activeW,
                            height: SizeConfig.h(0.6),
                            decoration: BoxDecoration(
                              color: data.color,
                              borderRadius: Spacing.radius(1.0),
                            ),
                          ),
                          // Circle Thumb dot
                          Positioned(
                            left: thumbLeft,
                            child: Container(
                              width: thumbSize,
                              height: thumbSize,
                              decoration: BoxDecoration(
                                color: data.color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.kWhite,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShimmerFleetStatusBarChart extends StatelessWidget {
  const _ShimmerFleetStatusBarChart();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.kLightGreyBg,
      highlightColor: AppColors.kWhite,
      child: Container(
        width: double.infinity,
        height: SizeConfig.h(28.0),
        padding: Spacing.all(4.5),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}
