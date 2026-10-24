import 'package:flutter/material.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';

class VsAppBar extends StatelessWidget {
  final DeviceModel device;

  const VsAppBar({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: SizeConfig.h(12.0),
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      leading: Center(
        child: ZoomTapWidget(
          onTap: Nav.back,
          child: Padding(
            padding: Spacing.all(2.0),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.kWhite,
              size: 20,
            ),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.kHeaderGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: Spacing.hv(5.0, 1.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: device.isOnline
                              ? AppColors.klightGreenColor
                              : AppColors.kgrey,
                          shape: BoxShape.circle,
                          boxShadow: device.isOnline
                              ? [
                                  BoxShadow(
                                    color: AppColors.klightGreenColor
                                        .withValues(alpha: 0.4),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  )
                                ]
                              : null,
                        ),
                      ),
                      Spacing.x(1.5),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: CustomTextWidget(
                            text: device.name,
                            style: TextStyle(
                              color: AppColors.kWhite,
                              fontSize: Spacing.font(2.2),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Spacing.y(0.25),
                  CustomTextWidget(
                    text: device.plateNumber ?? device.imei ?? '',
                    style: TextStyle(
                      color: AppColors.kWhite.withValues(alpha: 0.8),
                      fontSize: Spacing.font(1.3),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Spacing.y(1.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
