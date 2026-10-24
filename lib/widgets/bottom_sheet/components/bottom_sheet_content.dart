import 'package:flutter/material.dart';
import 'package:track_master/widgets/bottom_sheet/components/bottom_features_row.dart';
import 'package:track_master/widgets/bottom_sheet/components/contact_info_row.dart';
import 'package:track_master/widgets/bottom_sheet/components/fuel_info_row.dart';
import 'package:track_master/widgets/bottom_sheet/components/location_with_icon.dart';
import 'package:track_master/widgets/bottom_sheet/components/meter_bottom_text_content.dart';
import 'package:track_master/widgets/bottom_sheet/components/meter_icon.dart';
import 'package:track_master/widgets/bottom_sheet/components/vehicles_connectivity_row.dart';
import 'package:track_master/widgets/bottom_sheet/components/vehicles_info_row.dart';

class BottomSheetContent extends StatelessWidget {
  const BottomSheetContent({super.key});

  @override
  Widget build(BuildContext context) {
    var sized = MediaQuery.of(context).size;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const MeterIcon(),
        const MeterBottomTextContent(),
        Positioned(
          top: 130,
          bottom: 0,
          child: SizedBox(
            width: sized.width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                LocationWithIcon(sized: sized),
                const SizedBox(height: 10),
                const VehiclesInfoRow(),
                const SizedBox(height: 20),
                const VehiclesConnectivityRow(),
                const SizedBox(height: 20),
                const FuelInfoRow(),
                const SizedBox(height: 10),
                const ContactInfoRow(),
                const SizedBox(height: 10),
                const BottomFeaturesRow(),
              ],
            ),
          ),
        )
      ],
    );
  }
}
