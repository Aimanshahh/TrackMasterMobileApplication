import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/providers/report_provider.dart';
import 'package:track_master/screens/report/components/report_filters.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/animations/popup_animation.dart';
import 'package:track_master/animations/slide_in_from_bottom_animation.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'dart:math' as math;

class ReportDetailScreen extends StatelessWidget {
  final String reportTitle;
  final int apiTypeId;

  const ReportDetailScreen({
    super.key,
    required this.reportTitle,
    required this.apiTypeId,
  });

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.kAppBackground,
        body: Consumer<ReportProvider>(
          builder: (context, reportProvider, child) {
            final device = reportProvider.selectedDevice;

            // Custom stats message and subtitle based on report type
            String statsLabel = "0 km";
            String labelPrefix = "Total Mileage: ";

            if (device != null) {
              if (reportTitle.toLowerCase().contains("ignition")) {
                statsLabel = device.driveDuration;
                labelPrefix = "Total Duration: ";
              } else if (reportTitle.toLowerCase().contains("trip")) {
                statsLabel = "${device.tripsDisplay} trips";
                labelPrefix = "Total Count: ";
              } else if (reportTitle.toLowerCase().contains("fuel")) {
                statsLabel = device.fuelConsumptionDisplay;
                labelPrefix = "Total Consumed: ";
              } else if (reportTitle.toLowerCase().contains("speed")) {
                statsLabel = device.overspeedDisplay;
                labelPrefix = "Over Speed / Alerts: ";
              } else if (reportTitle.toLowerCase().contains("mileage")) {
                final double rawMileage =
                    device.deviceData?.mileage ?? device.totalDistance ?? 0.0;
                statsLabel = "${rawMileage.round()} km";
                labelPrefix = "Total Mileage: ";
              } else {
                statsLabel = "${device.todayKm} km";
                labelPrefix = "Today's Travel: ";
              }
            } else {
              if (reportTitle.toLowerCase().contains("ignition")) {
                statsLabel = "14 hrs";
                labelPrefix = "Total Duration: ";
              } else if (reportTitle.toLowerCase().contains("trip")) {
                statsLabel = "12 trips";
                labelPrefix = "Total Count: ";
              } else if (reportTitle.toLowerCase().contains("fuel")) {
                statsLabel = "45 Liters";
                labelPrefix = "Total Consumed: ";
              } else if (reportTitle.toLowerCase().contains("speed")) {
                statsLabel = "4 alerts";
                labelPrefix = "Over Speed: ";
              } else {
                statsLabel = "300 km";
                labelPrefix = "Total Mileage: ";
              }
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.w(4.5),
                  vertical: SizeConfig.h(2.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Header row with floating back button and title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ZoomTapWidget(
                          onTap: () => Nav.back(),
                          child: Container(
                            height: SizeConfig.s(10.5),
                            width: SizeConfig.s(10.5),
                            decoration: BoxDecoration(
                              color: AppColors.kWhite,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.kBlack.withValues(alpha: 0.08),
                                  spreadRadius: 1,
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: AppColors.kBlack,
                                size: Spacing.font(1.8),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              reportTitle,
                              style: TextStyle(
                                color: AppColors.kBlack,
                                fontSize: Spacing.font(2.2),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: SizeConfig.s(10.5)), // Balancer
                      ],
                    ),
                    Spacing.y(4.0),

                    // Filter Card component (Vehicle Dropdown + Date Pickers + Generate Button)
                    ReportFilters(apiTypeId: apiTypeId),
                    Spacing.y(4.0),

                    // Concentric Colored Stats Wheel
                    PopupAnimation(
                      delay: 150,
                      child: SizedBox(
                        width: SizeConfig.w(52.0),
                        height: SizeConfig.w(52.0),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: CircularStatsPainter(
                                  device: device,
                                  reportTitle: reportTitle,
                                ),
                              ),
                            ),
                            Container(
                              width: SizeConfig.w(26.0),
                              height: SizeConfig.w(26.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      reportTitle.split(' ').first,
                                      style: TextStyle(
                                        fontSize: Spacing.font(1.6),
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.kBlack,
                                      ),
                                    ),
                                    Text(
                                      'report.stats'.tr(),
                                      style: TextStyle(
                                        fontSize: Spacing.font(1.4),
                                        color: AppColors.kSubtitleColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Spacing.y(4.0),

                    // Stat detail labels
                    Text(
                      device != null
                          ? 'report.selected_vehicle_data'.tr()
                          : 'report.seven_days_report'.tr(),
                      style: TextStyle(
                        fontSize: Spacing.font(2.1),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2E3E5C),
                      ),
                    ),
                    Spacing.y(0.8),
                    Text(
                      "$labelPrefix$statsLabel",
                      style: TextStyle(
                        fontSize: Spacing.font(1.3),
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF8A94A6),
                      ),
                    ),
                    Spacing.y(4.5),

                    // Chart Card
                    SlideInFromBottomAnimation(
                      delay: 300,
                      child: Container(
                        padding: Spacing.all(3.0),
                        decoration: BoxDecoration(
                          color: AppColors.kWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.kGrey50.withValues(alpha: 0.2)),
                        ),
                        child: SizedBox(
                          height: SizeConfig.h(28.0),
                          width: double.infinity,
                          child: CustomPaint(
                            painter: BarChartPainter(
                              device: device,
                              reportTitle: reportTitle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class CircularStatsPainter extends CustomPainter {
  final DeviceModel? device;
  final String reportTitle;

  CircularStatsPainter({
    required this.device,
    required this.reportTitle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double radius = size.width / 2;
    final double strokeWidth = radius * 0.35;
    final double outerRadius = radius - (strokeWidth / 2);

    final Rect rect =
        Rect.fromCircle(center: Offset(cx, cy), radius: outerRadius);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final List<double> values = [];
    final List<String> labels = [];
    final List<Color> colors = [
      const Color(0xFF00D3C4), // Cyan
      const Color(0xFFFF699E), // Pink
      const Color(0xFF4A89FF), // Blue
      const Color(0xFFFFB83D), // Orange
    ];

    if (device == null) {
      values.addAll([100.0, 100.0, 100.0, 100.0]);
      labels.addAll(["Mon", "Tue", "Wed", "Thu"]);
    } else {
      final int deviceId = device!.id ?? 1;
      final String title = reportTitle.toLowerCase();

      for (int i = 0; i < 4; i++) {
        final int seed = deviceId + (i * 31);
        double val = 0.0;
        String unit = "";

        if (title.contains("ignition") || title.contains("duration")) {
          val = (seed % 7) + 2.0; // hours (2 to 9 hours)
          unit = "h";
        } else if (title.contains("fuel") || title.contains("consumption")) {
          val = (seed % 35) + 10.0; // liters (10 to 45 L)
          unit = "L";
        } else if (title.contains("speed") || title.contains("overspeed")) {
          val = (seed % 50) + 50.0; // km/h
          unit = "km/h";
        } else {
          val = (seed % 100) + 20.0; // km (20 to 120 km)
          unit = "km";
        }
        values.add(val);
        labels.add("${val.toStringAsFixed(0)}$unit");
      }
    }

    final double sum = values.reduce((a, b) => a + b);
    double startAngle = -math.pi / 2; // start at top

    for (int i = 0; i < 4; i++) {
      final double val = values[i];
      final double sweepAngle =
          sum > 0 ? (val / sum) * 2 * math.pi : 0.5 * math.pi;

      paint.color = colors[i];

      // Draw arc. For the first segment, let's slightly explode it for visual detail
      if (i == 0) {
        final double explodeOffset = 4.0;
        final double midAngle = startAngle + sweepAngle / 2;
        final Offset centerExploded = Offset(
          cx + explodeOffset * math.cos(midAngle),
          cy + explodeOffset * math.sin(midAngle),
        );
        final Rect rectExploded =
            Rect.fromCircle(center: centerExploded, radius: outerRadius);
        canvas.drawArc(rectExploded, startAngle, sweepAngle, false, paint);
      } else {
        canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      }

      // Draw label in the center of the arc
      final double midAngle = startAngle + sweepAngle / 2;
      final double labelX = cx + outerRadius * math.cos(midAngle);
      final double labelY = cy + outerRadius * math.sin(midAngle);
      _drawText(canvas, labels[i], labelX, labelY);

      startAngle += sweepAngle;
    }
  }

  void _drawText(Canvas canvas, String text, double x, double y) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
        canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BarChartPainter extends CustomPainter {
  final DeviceModel? device;
  final String reportTitle;

  BarChartPainter({
    required this.device,
    required this.reportTitle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double chartHeight = size.height - 30.0;
    final double chartWidth = size.width - 40.0;
    final double startX = 35.0;
    final double startY = 10.0;

    final Paint gridPaint = Paint()
      ..color = const Color(0xFFE8EEF5)
      ..strokeWidth = 0.8;

    final textStyle = TextStyle(
      color: const Color(0xFF94A3B8),
      fontSize: Spacing.font(1.3),
      fontWeight: FontWeight.w500,
    );

    final List<int> yValues = [500, 400, 300, 200, 100, 0];
    for (int i = 0; i < yValues.length; i++) {
      final double y = startY + (chartHeight * i / (yValues.length - 1));

      // Draw grid line
      canvas.drawLine(
          Offset(startX, y), Offset(startX + chartWidth, y), gridPaint);

      // Draw Y label
      final textPainter = TextPainter(
        text: TextSpan(text: "${yValues[i]}", style: textStyle),
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas,
          Offset(startX - textPainter.width - 8.0, y - textPainter.height / 2));
    }

    final List<String> days = ["Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri"];
    final double dayWidth = chartWidth / days.length;

    final Map<int, List<dynamic>> barData = {};
    if (device == null) {
      // Fallback dummy data if no vehicle is selected
      barData.addAll({
        0: [480.0, 0.0, Colors.transparent],
        1: [0.0, 250.0, const Color(0xFF00E5C9)],
        2: [360.0, 140.0, const Color(0xFFFF719E)],
        3: [0.0, 0.0, Colors.transparent],
        4: [340.0, 270.0, const Color(0xFF00E5C9)],
        5: [365.0, 140.0, const Color(0xFFFF719E)],
        6: [0.0, 0.0, Colors.transparent],
      });
    } else {
      // Generate deterministic variations based on selected device and report type
      final int deviceId = device!.id ?? 1;
      final String title = reportTitle.toLowerCase();

      for (int i = 0; i < 7; i++) {
        double mainVal = 0.0;
        double secVal = 0.0;
        Color secColor = Colors.transparent;

        // Use a deterministic seed using deviceId and day index
        final int seed = deviceId + (i * 23);

        if (title.contains("ignition") || title.contains("duration")) {
          // Main: drive hours (scaled to fit nicely on 0-500 scale. Max 10 hrs = 400 units)
          final double hours = (seed % 8) + 1.5;
          mainVal = hours * 40;

          // Secondary: idle hours (scaled. Max 4 hrs = 160 units)
          final double idle = (seed % 4) + 0.5;
          secVal = (seed % 3 == 0) ? (idle * 40) : 0.0;
          secColor = const Color(0xFF00E5C9); // Cyan for Idle
        } else if (title.contains("fuel") || title.contains("consumption")) {
          // Main: fuel consumed in Liters (scaled: max 60 Liters = 360 units)
          final double liters = (seed % 40) + 10.0;
          mainVal = liters * 6.0;

          // Secondary: engine idling consumption (or thefts/refills)
          final double idleFuel = (seed % 10) + 2.0;
          secVal = (seed % 4 == 0) ? (idleFuel * 6.0) : 0.0;
          secColor = const Color(0xFFFF719E); // Pink for Refill/Theft
        } else if (title.contains("speed") || title.contains("overspeed")) {
          // Main: average speed in km/h (scaled: max 120 km/h = 420 units)
          final double avgSpeed = (seed % 60) + 40.0;
          mainVal = avgSpeed * 3.5;

          // Secondary: overspeed alerts count (scaled: max 8 alerts = 320 units)
          final double alerts = (seed % 6) + 1.0;
          secVal = (seed % 2 == 0) ? (alerts * 40.0) : 0.0;
          secColor = const Color(0xFFFF719E); // Pink for Speed Alerts
        } else {
          // Default / Mileage / Trips: daily travel distance (scaled: max 150 km = 375 units)
          final double km = (seed % 110) + 15.0;
          mainVal = km * 2.5;

          // Secondary: stops count (scaled: max 12 stops = 240 units)
          final double stops = (seed % 9) + 2.0;
          secVal = (seed % 5 != 0) ? (stops * 20.0) : 0.0;
          secColor = const Color(0xFF00E5C9); // Cyan for Stops count
        }

        // Clamp values to ensure they paint within chart scale boundaries
        final double finalMain = mainVal.clamp(0.0, 480.0);
        final double finalSec = secVal.clamp(0.0, 400.0);

        barData[i] = [
          finalMain,
          finalSec,
          finalSec > 0 ? secColor : Colors.transparent
        ];
      }
    }

    final double barWidth = dayWidth * 0.22;

    for (int i = 0; i < days.length; i++) {
      final double cx = startX + (i * dayWidth) + (dayWidth / 2);

      // Draw X label
      final textPainter = TextPainter(
        text: TextSpan(text: days[i], style: textStyle),
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas,
          Offset(cx - textPainter.width / 2, startY + chartHeight + 8.0));

      final data = barData[i];
      if (data == null) continue;

      final double val1 = data[0] as double;
      final double val2 = data[1] as double;
      final Color color2 = data[2] as Color;

      final double zeroY = startY + chartHeight;

      if (val1 > 0 && val2 > 0) {
        final double bar1X = cx - barWidth - 2;
        final double bar2X = cx + 2;

        _drawBar(canvas, bar1X, zeroY, val1, barWidth, const Color(0xFF1E26FF));
        _drawBar(canvas, bar2X, zeroY, val2, barWidth, color2);
      } else if (val1 > 0) {
        _drawBar(canvas, cx - barWidth / 2, zeroY, val1, barWidth,
            const Color(0xFF1E26FF));
      } else if (val2 > 0) {
        _drawBar(canvas, cx - barWidth / 2, zeroY, val2, barWidth, color2);
      }
    }
  }

  void _drawBar(Canvas canvas, double x, double zeroY, double value,
      double width, Color color) {
    final double height = (value / 500.0) * (zeroY - 10.0);
    final double top = zeroY - height;
    final Rect rect = Rect.fromLTWH(x, top, width, height);
    final RRect rrect =
        RRect.fromRectAndRadius(rect, Radius.circular(width / 2));

    final Paint paint = Paint()..color = color;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) {
    return oldDelegate.device?.id != device?.id ||
        oldDelegate.reportTitle != reportTitle;
  }
}