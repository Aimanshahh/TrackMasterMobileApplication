import 'package:flutter/material.dart';
import 'package:track_master/widgets/bottom_sheet/components/vehicle_info_card.dart';

class VehiclesInfoRow extends StatelessWidget {
  const VehiclesInfoRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        VehicleInfoCard(
          imageWidget: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Image.asset(
                "assets/icons/bottom/todaya.png",
                width: 39,
                height: 49,
              ),
              Image.asset(
                "assets/icons/bottom/todayb.png",
                width: 47,
                height: 31,
              ),
            ],
          ),
          title: "Today KM",
          value: "0",
        ),
        VehicleInfoCard(
          imageWidget: Image.asset("assets/icons/bottom/running.png", height: 51, width: 51),
          title: "Running Time",
          value: "0min",
        ),
        VehicleInfoCard(
          imageWidget: Image.asset("assets/icons/bottom/timer.png", height: 51, width: 51),
          title: "From Last Stop",
          value: "9815:23",
        ),
        VehicleInfoCard(
          imageWidget: Image.asset("assets/icons/bottom/stoplocation.png", height: 51, width: 46),
          title: "From Last Stop",
          value: "0 KM",
        )
      ],
    );
  }
}
