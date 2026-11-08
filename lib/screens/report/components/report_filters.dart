import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/report_provider.dart';
import 'package:track_master/providers/vehicles_provider.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/widgets/button/custom_button.dart';
import 'dart:developer' as developer;

class ReportFilters extends StatefulWidget {
  final int apiTypeId;

  const ReportFilters({
    super.key,
    required this.apiTypeId,
  });

  @override
  State<ReportFilters> createState() => _ReportFiltersState();
}

class _ReportFiltersState extends State<ReportFilters> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<ReportProvider, VehiclesProvider>(
      builder: (context, reportProvider, vehiclesProvider, child) {
        final devices = vehiclesProvider.allDevices;
        final selectedDevice = reportProvider.selectedDevice;

        final String formattedStart = reportProvider.startDate != null
            ? DateFormat('yyyy-MM-dd').format(reportProvider.startDate!)
            : 'report.select_start_date'.tr();

        final String formattedEnd = reportProvider.endDate != null
            ? DateFormat('yyyy-MM-dd').format(reportProvider.endDate!)
            : 'report.select_end_date'.tr();

        return Container(
          padding: Spacing.all(4.0),
          decoration: BoxDecoration(
            color: AppColors.kWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.kGrey50.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Vehicle Selector
              Text(
                "report.select_vehicle".tr(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                ),
              ),
              Spacing.y(1.0),
              Container(
                width: double.infinity,
                padding: Spacing.hv(3.0, 0.5),
                decoration: BoxDecoration(
                  color: AppColors.klightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<DeviceModel>(
                    value: selectedDevice != null &&
                            devices.any((d) => d.id == selectedDevice.id)
                        ? devices.firstWhere((d) => d.id == selectedDevice.id)
                        : null,
                    hint: Text(
                      "report.choose_vehicle".tr(),
                      style: const TextStyle(
                        color: AppColors.kSubtitleColor,
                        fontSize: 14,
                      ),
                    ),
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    dropdownColor: AppColors.kWhite,
                    onChanged: (DeviceModel? value) {
                      reportProvider.selectDevice(value);
                    },
                    items: devices.map((DeviceModel device) {
                      return DropdownMenuItem<DeviceModel>(
                        value: device,
                        child: Text(
                          device.plateNumber?.isNotEmpty == true
                              ? "${device.name} (${device.plateNumber})"
                              : device.name,
                          style: const TextStyle(
                            color: AppColors.kBlack,
                            fontSize: 14,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Spacing.y(2.5),

              // 2. Date Pickers Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "report.from_date_label".tr(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.kBlack,
                          ),
                        ),
                        Spacing.y(1.0),
                        ZoomTapWidget(
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate:
                                  reportProvider.startDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              reportProvider.selectStartDate(picked);
                            }
                          },
                          child: Container(
                            padding: Spacing.hv(3.0, 2.5),
                            decoration: BoxDecoration(
                              color: AppColors.klightGrey,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    formattedStart,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.kBlack,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  size: 18,
                                  color: AppColors.kSubtitleColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacing.x(3.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "report.to_date_label".tr(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.kBlack,
                          ),
                        ),
                        Spacing.y(1.0),
                        ZoomTapWidget(
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate:
                                  reportProvider.endDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              reportProvider.selectEndDate(picked);
                            }
                          },
                          child: Container(
                            padding: Spacing.hv(3.0, 2.5),
                            decoration: BoxDecoration(
                              color: AppColors.klightGrey,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    formattedEnd,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.kBlack,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.calendar_month_outlined,
                                  size: 18,
                                  color: AppColors.kSubtitleColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Spacing.y(3.5),

              // 3. Generate Button
              Center(
                child: CustomButtonWidget(
                  borderRadius: 100,
                  width: double.infinity,
                  backgroundColor: AppColors.kPrimary,
                  loading: reportProvider.isGenerating,
                  onTap: () {
                    developer.log(
                      '\x1B[33m⚡ [ReportFilters] Generate Report button clicked. apiTypeId: ${widget.apiTypeId}, Device: ${reportProvider.selectedDevice?.name} (ID: ${reportProvider.selectedDevice?.id}), Dates: ${reportProvider.startDate} to ${reportProvider.endDate}\x1B[0m',
                      name: 'ReportFilters',
                    );

                    reportProvider.generateReport(
                      context,
                      apiTypeId: widget.apiTypeId,
                    );
                  },
                  text: Text(
                    "report.generate_report".tr(),
                    style: const TextStyle(
                      color: AppColors.kWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
