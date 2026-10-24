import 'package:flutter/material.dart';
import 'package:track_master/widgets/bottom_sheet/components/contact_info_card.dart';

class ContactInfoRow extends StatelessWidget {
  const ContactInfoRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ContactInfoCard(
          text1: "Add",
          text2: "Reminders",
          imageIcon: Image.asset("assets/icons/bottom/bell.png", width: 45, height: 53),
        ),
        ContactInfoCard(
          text1: "Call",
          text2: "Driver",
          imageIcon: Image.asset("assets/icons/bottom/telephone.png", width: 45, height: 53),
        ),
        ContactInfoCard(
          text1: "Update",
          text2: "Icon",
          imageIcon: Image.asset("assets/icons/bottom/car.png", width: 45, height: 53),
        ),
        ContactInfoCard(
          text1: "Update",
          text2: "Speed Limit",
          imageIcon: Image.asset("assets/icons/bottom/speed.png", width: 45, height: 53),
        ),
        ContactInfoCard(
          text1: "Cost",
          text2: "Per Ltr",
          imageIcon: Image.asset("assets/icons/bottom/cost.png", width: 45, height: 53),
        ),
        ContactInfoCard(
          text1: "Parking",
          text2: "Per Ltr",
          imageIcon: Image.asset("assets/icons/bottom/park.png", width: 45, height: 53),
        ),
        const SizedBox(width: 5)
      ],
    );
  }
}
