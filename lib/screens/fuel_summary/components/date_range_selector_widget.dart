import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/fuel_summary_provider.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/widgets/text/custom_text.dart';

/// Interactive date selector widget that triggers updates on the provider.
class DateRangeSelectorWidget extends StatelessWidget {
  const DateRangeSelectorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<FuelSummaryProvider, VehiclesProvider>(
      builder: (context, fuelProvider, vehiclesProvider, child) {
        final devices = vehiclesProvider.allDevices;
        
        final startDateDisplay = fuelProvider.dateFromController.text.split(' ')[0];
        final endDateDisplay = fuelProvider.dateToController.text.split(' ')[0];

        return Container(
          margin: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(3.5),
            vertical: SizeConfig.h(0.6),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(4.0),
            vertical: SizeConfig.h(1.5),
          ),
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.kGrey50.withValues(alpha: .3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Start Date Picker Button
              Expanded(
                child: ZoomTapWidget(
                  onTap: () async {
                    final selectedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().subtract(const Duration(days: 7)),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (selectedDate != null && context.mounted) {
                      fuelProvider.updateStartDate(
                        context,
                        selectedDate,
                        devices,
                        hasDeviceError: vehiclesProvider.hasError,
                        deviceErrorMessage: vehiclesProvider.errorMessage,
                      );
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.w(3.0),
                      vertical: SizeConfig.h(1.2),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.kbackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          color: AppColors.kPrimary,
                          size: 16,
                        ),
                        SizedBox(width: SizeConfig.w(2.0)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextWidget(
                                text: "report.from_date_label".tr(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.kborderGrey,
                                ),
                              ),
                              SizedBox(height: SizeConfig.h(0.2)),
                              CustomTextWidget(
                                text: startDateDisplay,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.kBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: SizeConfig.w(3.0)),
              // End Date Picker Button
              Expanded(
                child: ZoomTapWidget(
                  onTap: () async {
                    final selectedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (selectedDate != null && context.mounted) {
                      fuelProvider.updateEndDate(
                        context,
                        selectedDate,
                        devices,
                        hasDeviceError: vehiclesProvider.hasError,
                        deviceErrorMessage: vehiclesProvider.errorMessage,
                      );
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: SizeConfig.w(3.0),
                      vertical: SizeConfig.h(1.2),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.kbackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          color: AppColors.kPrimary,
                          size: 16,
                        ),
                        SizedBox(width: SizeConfig.w(2.0)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomTextWidget(
                                text: "report.to_date_label".tr(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.kborderGrey,
                                ),
                              ),
                              SizedBox(height: SizeConfig.h(0.2)),
                              CustomTextWidget(
                                text: endDateDisplay,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.kBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
