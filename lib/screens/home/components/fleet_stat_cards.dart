import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/fade_in_widget.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:shimmer/shimmer.dart';

/// Displays the 3 overview stat cards (Running, Idle, Parked) side-by-side.
///
/// Follows strict architecture rules:
///   - Reusable widget with Selector for selective rebuilds
///   - Exact mirror-to-mirror styling of the cards
///   - Custom wave drawing for the bottom chart on each card
class FleetStatCards extends StatelessWidget {
  const FleetStatCards({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLoading = context.watch<VehiclesProvider>().isLoading;
    if (isLoading) {
      return const _ShimmerFleetStatCards();
    }
    return Selector<VehiclesProvider, DeviceStatusSummary>(
      selector: (_, p) => p.statusSummary,
      builder: (context, summary, _) {
        final List<_StatCardData> cards = [
          _StatCardData(
            label: 'vehicles.running'.tr(),
            count: summary.running,
            icon: Icons.directions_car_rounded,
            color: AppColors.klightGreenColor,
            fillStart: AppColors.klightGreenColor.withValues(alpha: 0.15),
            fillEnd: AppColors.klightGreenColor.withValues(alpha: 0.0),
          ),
          _StatCardData(
            label: 'vehicles.idle'.tr(),
            count: summary.idle,
            icon: Icons.pause_rounded,
            color: AppColors.korangelight,
            fillStart: AppColors.korangelight.withValues(alpha: 0.15),
            fillEnd: AppColors.korangelight.withValues(alpha: 0.0),
          ),
          _StatCardData(
            label: 'vehicles.parked'.tr(),
            count: summary.stopped,
            icon: Icons.local_parking_rounded,
            color: AppColors.kParkedColor,
            fillStart: AppColors.kParkedColor.withValues(alpha: 0.15),
            fillEnd: AppColors.kParkedColor.withValues(alpha: 0.0),
          ),
        ];

        return Row(
          children: cards.asMap().entries.map((entry) {
            final idx = entry.key;
            final card = entry.value;
            return Expanded(
              child: Padding(
                padding: Spacing.only(
                  left: idx == 0 ? 0 : 1.5,
                  right: idx == cards.length - 1 ? 0 : 1.5,
                ),
                child: FadeInWidget(
                  delay: idx * 100,
                  duration: const Duration(milliseconds: 400),
                  child: _StatCard(data: card),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

// ─── Private Data Class ──────────────────────────────────────────────────────

class _StatCardData {
  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final Color fillStart;
  final Color fillEnd;

  const _StatCardData({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.fillStart,
    required this.fillEnd,
  });
}

// ─── Individual Card Widget ──────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final _StatCardData data;

  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: SizeConfig.h(19.0),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: Spacing.radius(4.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.kLighterGreyBorderColor.withValues(alpha: 0.4),
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: Spacing.radius(4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: Spacing.only(left: 3.5, right: 3.5, top: 3.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon Circle
                  Container(
                    padding: Spacing.all(1.5),
                    decoration: BoxDecoration(
                      color: data.color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      data.icon,
                      color: data.color,
                      size: Spacing.icon(4.5),
                    ),
                  ),
                  Spacing.y(1.2),
                  Text(
                    '${data.count}',
                    style: TextStyle(
                      color: data.color,
                      fontSize: Spacing.font(2.8),
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    data.label,
                    style: TextStyle(
                      color: AppColors.kBlack,
                      fontSize: Spacing.font(1.5),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Wave Chart at bottom
            SizedBox(
              height: SizeConfig.h(4.2),
              width: double.infinity,
              child: CustomPaint(
                painter: _MiniSparklinePainter(
                  lineColor: data.color,
                  fillGradientStart: data.fillStart,
                  fillGradientEnd: data.fillEnd,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Custom Painter for Sparkline Wave ───────────────────────────────────────

class _MiniSparklinePainter extends CustomPainter {
  final Color lineColor;
  final Color fillGradientStart;
  final Color fillGradientEnd;

  const _MiniSparklinePainter({
    required this.lineColor,
    required this.fillGradientStart,
    required this.fillGradientEnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final path = Path();
    final width = size.width;
    final height = size.height;

    // Coordinates to form a beautiful wave matching the image
    final points = [
      Offset(0, height * 0.95),
      Offset(width * 0.15, height * 0.9),
      Offset(width * 0.3, height * 0.55),
      Offset(width * 0.45, height * 0.8),
      Offset(width * 0.6, height * 0.45),
      Offset(width * 0.75, height * 0.6),
      Offset(width * 0.9, height * 0.25),
      Offset(width, height * 0.3),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final xc = (p0.dx + p1.dx) / 2;
      final yc = (p0.dy + p1.dy) / 2;
      path.quadraticBezierTo(p0.dx, p0.dy, xc, yc);
    }
    path.lineTo(points.last.dx, points.last.dy);

    // Create fill path
    final fillPath = Path.from(path);
    fillPath.lineTo(width, height);
    fillPath.lineTo(0, height);
    fillPath.close();

    fillPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [fillGradientStart, fillGradientEnd],
    ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw end dot
    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(points.last, 3.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShimmerFleetStatCards extends StatelessWidget {
  const _ShimmerFleetStatCards();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.kLightGreyBg,
      highlightColor: AppColors.kWhite,
      child: Row(
        children: List.generate(3, (index) {
          return Expanded(
            child: Padding(
              padding: Spacing.only(
                left: index == 0 ? 0 : 1.5,
                right: index == 2 ? 0 : 1.5,
              ),
              child: Container(
                height: SizeConfig.h(13.0),
                decoration: BoxDecoration(
                  color: AppColors.kWhite,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
