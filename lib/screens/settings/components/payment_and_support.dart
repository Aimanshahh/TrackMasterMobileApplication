import 'package:flutter/material.dart';
import 'package:track_master/screens/settings/components/payment_cards.dart';
import 'package:track_master/screens/settings/components/bank_details_dialog.dart';
import 'package:track_master/screens/chat/screen.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/utils/spacing.dart';

class PaymentAndSupport extends StatelessWidget {
  const PaymentAndSupport({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const BankDetailsDialog(),
              );
            },
            child: const PaymentsCard(
              title: "Pay Now",
              icon: "assets/Images/pay.png",
            ),
          ),
        ),
        Spacing.x(2.5),
        Expanded(
          child: GestureDetector(
            onTap: () {
              Nav.to(const ChatScreen());
            },
            child: const PaymentsCard(
              title: "Support",
              icon: "assets/Images/support.png",
            ),
          ),
        ),
      ],
    );
  }
}
