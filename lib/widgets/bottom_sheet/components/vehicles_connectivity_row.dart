import 'package:flutter/material.dart';
import 'package:track_master/widgets/bottom_sheet/components/connectivity_card.dart';

class VehiclesConnectivityRow extends StatelessWidget {
  const VehiclesConnectivityRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ConnectivityCard(
          status: "online",
          iconWidget: Image.asset("assets/icons/bottom/wifi.png", width: 37, height: 29),
        ),
        ConnectivityCard(
          status: "GPS",
          iconWidget: Image.asset("assets/icons/bottom/gps.png", width: 37, height: 37),
        ),
        ConnectivityCard(
          status: "Connect",
          iconWidget: Image.asset("assets/icons/bottom/connect.png", width: 37, height: 29),
        ),
        ConnectivityCard(
          status: "ON",
          iconWidget: Image.asset("assets/icons/bottom/on.png", width: 29, height: 29),
        )
      ],
    );
  }
}
