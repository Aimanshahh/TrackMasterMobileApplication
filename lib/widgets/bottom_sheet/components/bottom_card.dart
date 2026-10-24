import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class BottomCard extends StatelessWidget {
  final String imageIcon;
  final String title;
  const BottomCard({super.key, required this.imageIcon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(imageIcon, height: 50, width: 50),
        CustomTextWidget(
          text: title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        )
      ],
    );
  }
}
