import 'package:flutter/material.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/models/devices/device_model.dart';

class LocationAndTime extends StatelessWidget {
  const LocationAndTime({
    super.key,
    required this.sized,
    required this.device,
  });

  final Size sized;
  final DeviceModel device;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: Spacing.h(2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Flexible(
            child: Row(
              children: [
                Image.asset(
                  "assets/icons/logos/pin.png",
                  width: SizeConfig.w(6.0),
                ),
                Spacing.x(2.0),
                Flexible(
                  flex: 3,
                  child: CustomTextWidget(
                    text: device.displayAddress,
                    maxLines: 6,
                    style: const TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.kWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
          CustomTextWidget(
            text: device.formattedDate,
            style: const TextStyle(
              color: AppColors.kWhite, 
              fontWeight: FontWeight.w500, 
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
