import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class MeterBottomTextContent extends StatelessWidget {
  const MeterBottomTextContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: 30),
        CustomTextWidget(
          text: "0",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        CustomTextWidget(
          text: "KM/H",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        CustomTextWidget(
          text: "Device Time",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        CustomTextWidget(
          text: "JUL 29,2023 03:38:33 PM",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
