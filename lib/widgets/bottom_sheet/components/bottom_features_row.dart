import 'package:flutter/material.dart';
import 'package:track_master/widgets/bottom_sheet/components/bottom_card.dart';

class BottomFeaturesRow extends StatelessWidget {
  const BottomFeaturesRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        color: Color(0XFFD9D9D9),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BottomCard(
            imageIcon: "assets/icons/bottom/arrow.png",
            title: "LIVE",
          ),
          BottomCard(
            imageIcon: "assets/icons/bottom/play.png",
            title: "PLAY",
          ),
          BottomCard(
            imageIcon: "assets/icons/bottom/arrow.png",
            title: "TRIP",
          ),
          BottomCard(
            imageIcon: "assets/icons/bottom/alert.png",
            title: "ALERT",
          ),
          BottomCard(
            imageIcon: "assets/icons/bottom/lock.png",
            title: "LOCK",
          ),
        ],
      ),
    );
  }
}
