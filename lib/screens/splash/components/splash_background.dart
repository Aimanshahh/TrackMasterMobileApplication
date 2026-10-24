import 'package:flutter/material.dart';
import 'package:track_master/animations/pulse_animation.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';

class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.kWhite,
      child: Center(
        child: PulseAnimation(
          duration: const Duration(milliseconds: 1800),
          minScale: 0.85,
          maxScale: 1.15,
          child: Container(
            width: SizeConfig.w(50.0),
            height: SizeConfig.w(50.0),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Color(0x2EE0142C), // AppColors primary color shade representation
                  AppColors.kTransparent,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
