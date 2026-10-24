import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/screens/vehicles/components/vehicle_card.dart';
import 'package:track_master/utils/size_config.dart';

class VehiclesDetailsList extends StatelessWidget {
  const VehiclesDetailsList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VehiclesProvider>(
      builder: (context, provider, _) {
        // ── Initial loading: shimmer skeleton ────────────────────────────────
        if (provider.isLoading) {
          return _ShimmerList();
        }

        // ── Error state ──────────────────────────────────────────────────────
        if (provider.hasError) {
          return _ErrorView(
            message: provider.errorMessage,
            onRetry: () => provider.retry(),
          );
        }

        // ── Empty state ──────────────────────────────────────────────────────
        if (provider.isEmpty) {
          return const _EmptyView();
        }

        // ── Data list (scrolling handled by parent SingleChildScrollView) ────
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            top: SizeConfig.h(0.5),
            bottom: SizeConfig.h(2.0),
          ),
          itemCount: provider.displayedDevices.length +
              (provider.isPaginating ? 1 : 0),
          itemBuilder: (context, index) {
            // Bottom pagination loader
            if (index == provider.displayedDevices.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: SizeConfig.h(2.0)),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.kPrimary,
                    strokeWidth: 2.5,
                  ),
                ),
              );
            }

            final device = provider.displayedDevices[index];
            return ListFadeSlideAnimation(
              index: index,
              child: VehicleCard(device: device),
            );
          },
        );
      },
    );
  }
}

// ─── Shimmer loading skeleton ─────────────────────────────────────────────────

class _ShimmerList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        top: SizeConfig.h(0.5),
        bottom: SizeConfig.h(2.0),
      ),
      itemCount: 5,
      itemBuilder: (_, __) => _ShimmerCard(),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.kLightGreyBg,
      highlightColor: AppColors.kWhite,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.5),
          vertical: SizeConfig.h(0.6),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(3.0),
          vertical: SizeConfig.h(1.5),
        ),
        decoration: BoxDecoration(
          color: AppColors.kWhite,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            // Image placeholder
            Container(
              width: SizeConfig.w(22.0),
              height: SizeConfig.h(8.0),
              decoration: BoxDecoration(
                color: AppColors.kLightGreyBg,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            SizedBox(width: SizeConfig.w(3.0)),
            // Text placeholders
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerLine(width: SizeConfig.w(40), height: 12),
                  SizedBox(height: SizeConfig.h(0.8)),
                  _ShimmerLine(width: SizeConfig.w(55), height: 10),
                  SizedBox(height: SizeConfig.h(0.6)),
                  _ShimmerLine(width: SizeConfig.w(65), height: 10),
                  SizedBox(height: SizeConfig.h(1.2)),
                  Row(
                    children: List.generate(
                      4,
                      (_) => Padding(
                        padding: EdgeInsets.only(right: SizeConfig.w(4)),
                        child: Container(
                          width: SizeConfig.s(6.5),
                          height: SizeConfig.s(6.5),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.kLightGreyBg,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  final double width;
  final double height;

  const _ShimmerLine({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.kLightGreyBg,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

// ─── Error state ──────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SizeConfig.w(6.0),
          vertical: SizeConfig.h(6.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: SizeConfig.s(15),
              color: AppColors.kGrey50,
            ),
            SizedBox(height: SizeConfig.h(2.0)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.6,
                color: AppColors.kSubtitleColor,
              ),
            ),
            SizedBox(height: SizeConfig.h(2.5)),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.w(8.0),
                  vertical: SizeConfig.h(1.2),
                ),
                decoration: BoxDecoration(
                  color: AppColors.kPrimary,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'Retry',
                  style: TextStyle(
                    color: AppColors.kWhite,
                    fontWeight: FontWeight.w600,
                    fontSize: SizeConfig.textMultiplier * 1.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: SizeConfig.h(6.0)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_car_rounded,
              size: SizeConfig.s(15),
              color: AppColors.kGrey50,
            ),
            SizedBox(height: SizeConfig.h(2.0)),
            Text(
              'No vehicles found',
              style: TextStyle(
                fontSize: SizeConfig.textMultiplier * 1.6,
                color: AppColors.kSubtitleColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
