import 'package:flutter/material.dart';
import 'package:track_master/widgets/bottom_sheet/components/fuel_info_card.dart';
import 'package:track_master/constants/app_colors.dart';

class FuelInfoRow extends StatelessWidget {
  const FuelInfoRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FuelInfoCard(
                imageIcon: Image.asset(
                  "assets/icons/bottom/gaspump.png",
                  height: 50,
                  width: 40,
                  color: AppColors.kPrimary,
                ),
                title: "Fuel Mileage",
                value: "10 km/ltr",
              ),
              const SizedBox(height: 12),
              FuelInfoCard(
                imageIcon: Image.asset(
                  "assets/icons/bottom/gaspump.png",
                  height: 50,
                  width: 40,
                  color: AppColors.klightGreenColor,
                ),
                title: "Fuel Consumption",
                value: "0.00 ltr",
              ),
              const SizedBox(height: 12),
              FuelInfoCard(
                imageIcon: Image.asset(
                  "assets/icons/bottom/dollar.png",
                  height: 46,
                  width: 28,
                ),
                title: "Fuel Cost",
                value: "0.00 PKR",
              ),
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: Image.asset(
            "assets/icons/bottom/fuelstation.png",
            height: 124,
            width: 124,
          ),
        ),
      ],
    );
  }
}
