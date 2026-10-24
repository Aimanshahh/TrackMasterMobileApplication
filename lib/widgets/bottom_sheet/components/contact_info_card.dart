import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class ContactInfoCard extends StatelessWidget {
  final String text1;
  final String text2;
  final Widget imageIcon;
  const ContactInfoCard({
    super.key,
    required this.text1,
    required this.text2,
    required this.imageIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        imageIcon,
        CustomTextWidget(
          text: text1,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        CustomTextWidget(
          text: text2,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        )
      ],
    );
  }
}
