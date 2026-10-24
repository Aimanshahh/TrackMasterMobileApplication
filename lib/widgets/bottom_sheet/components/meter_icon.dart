import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';

class MeterIcon extends StatelessWidget {
  const MeterIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -30,
      left: 10,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.kbottomsheet,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Image.asset(
                  "assets/icons/logos/meter.png",
                  height: 80,
                  width: 80,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Row(
              children: [
                Image.asset("assets/icons/bottom/circular.png", height: 24, width: 24),
                const SizedBox(width: 8),
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Status: ',
                        style: TextStyle(fontSize: 20, color: AppColors.kBlack),
                      ),
                      TextSpan(
                        text: 'Running',
                        style: TextStyle(
                            fontSize: 20,
                            color: AppColors.kBlack,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 30.0, top: 40),
              child: Image.asset(
                "assets/icons/vehicle/startstop.png",
                height: 64,
                width: 64,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
