import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class ConnectivityCard extends StatelessWidget {
  final String status;
  final Widget iconWidget;
  const ConnectivityCard({super.key, required this.status, required this.iconWidget});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        iconWidget,
        CustomTextWidget(
          text: status,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        )
      ],
    );
  }
}
