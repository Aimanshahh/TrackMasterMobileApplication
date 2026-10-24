import 'dart:async';
import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/providers/splash_provider.dart';

class AnimatedSplashContent extends StatefulWidget {
  const AnimatedSplashContent({super.key});

  @override
  State<AnimatedSplashContent> createState() => _AnimatedSplashContentState();
}

class _AnimatedSplashContentState extends State<AnimatedSplashContent>
    with TickerProviderStateMixin {
  late AnimationController logoController;
  late AnimationController orbitController;
  late AnimationController textController;

  late Animation<double> logoScale;
  late Animation<double> logoOpacity;
  late Animation<double> textOpacity;

  @override
  void initState() {
    super.initState();

    logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    logoScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: logoController, curve: Curves.easeOutBack),
    );

    logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: logoController, curve: Curves.easeIn),
    );

    textOpacity = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: textController, curve: Curves.easeInOut),
    );

    logoController.forward();

    // Trigger next page navigation using SplashProvider after 2700 milliseconds.
    // (Combining with provider's internal 300ms delay to make total splash screen duration exactly 3 seconds).
    Timer(const Duration(milliseconds: 2700), () {
      if (mounted) {
        context.read<SplashProvider>().startTimer();
      }
    });
  }

  @override
  void dispose() {
    logoController.dispose();
    orbitController.dispose();
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const darkBlue = Color(0xFF1F4A68);
    const red = Color(0xFFE21B2D);

    return SafeArea(
      child: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            logoController,
            orbitController,
            textController,
          ]),
          builder: (context, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 180,
                  width: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Rotating red orbit/dots
                      Transform.rotate(
                        angle: orbitController.value * 2 * math.pi,
                        child: CustomPaint(
                          size: const Size(200, 140),
                          painter: OrbitPainter(),
                        ),
                      ),
                      // Logo in center with zoom + fade
                      FadeTransition(
                        opacity: logoOpacity,
                        child: ScaleTransition(
                          scale: logoScale,
                          child: Image.asset(
                            'assets/Images/splash.png',
                            width: 250,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 35),

                // Blinking Loading Text
                FadeTransition(
                  opacity: textOpacity,
                  child: Text(
                    'app.loading'.tr(),
                    style: const TextStyle(
                      color: darkBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Linear Progress bar
                SizedBox(
                  width: 150,
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(red),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const red = Color(0xFFE21B2D);

    final orbitPaint = Paint()
      ..color = red.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final dotPaint = Paint()
      ..color = red.withOpacity(0.85)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width,
        height: size.height * 0.72,
      ),
      orbitPaint,
    );

    final dots = [
      Offset(center.dx - size.width * 0.43, center.dy),
      Offset(center.dx + size.width * 0.43, center.dy),
      Offset(center.dx, center.dy - size.height * 0.36),
      Offset(center.dx, center.dy + size.height * 0.36),
    ];

    for (final dot in dots) {
      canvas.drawCircle(dot, 4.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
