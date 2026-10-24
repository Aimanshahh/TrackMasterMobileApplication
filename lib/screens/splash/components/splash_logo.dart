import 'package:flutter/material.dart';
import 'package:track_master/animations/floating_widget.dart';
import 'package:track_master/animations/popup_animation.dart';
import 'package:track_master/constants/icons.dart';
import 'package:track_master/utils/size_config.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupAnimation(
      delay: 200,
      duration: const Duration(milliseconds: 1000),
      startScale: 0.5,
      child: FloatingWidget(
        floatRange: SizeConfig.h(2.0),
        duration: const Duration(seconds: 3),
        child: SizedBox(
          width: SizeConfig.w(70.0),
          child: Image.asset(
            AppIcons.logo,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
