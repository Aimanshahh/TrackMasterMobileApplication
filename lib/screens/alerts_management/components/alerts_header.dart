import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/screens/create_edit_alert/screen.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/navigations/nav.dart';

class AlertsHeader extends StatelessWidget {
  final int count;

  const AlertsHeader({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ZoomTapWidget(
              onTap: () => Nav.back(),
              child: Padding(
                padding: Spacing.all(2.0),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.kBlack,
                  size: Spacing.icon(5.0),
                ),
              ),
            ),
            ZoomTapWidget(
              onTap: () => Nav.to(const CreateEditAlertScreen()),
              child: Container(
                padding: Spacing.hv(4.0, 1.0),
                decoration: BoxDecoration(
                  color: AppColors.kbluelight,
                  borderRadius: Spacing.radius(5.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: AppColors.kWhite, size: Spacing.icon(4.0)),
                    Spacing.x(1.0),
                    Text(
                      "Add",
                      style: TextStyle(
                        color: AppColors.kWhite,
                        fontSize: Spacing.font(1.5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Spacing.y(1.5),
        Text(
          "$count alerts configured",
          style: TextStyle(
            color: AppColors.kborderGrey,
            fontSize: Spacing.font(1.5),
            fontWeight: FontWeight.w500,
          ),
        ),
        Spacing.y(0.5),
        Text(
          "Alerts\nManagement",
          style: TextStyle(
            color: AppColors.kBlack,
            fontSize: Spacing.font(3.2),
            fontWeight: FontWeight.bold,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}
