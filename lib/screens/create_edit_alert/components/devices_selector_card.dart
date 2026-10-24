import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/providers/alerts_management_provider.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';

class DevicesSelectorCard extends StatelessWidget {
  final AlertsManagementProvider provider;
  final List<DeviceModel> devices;

  const DevicesSelectorCard({
    super.key,
    required this.provider,
    required this.devices,
  });

  void _showMultiSelectDevicesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: AppColors.kWhite,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                "alerts.select_devices".tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                  fontFamily: 'Mulish',
                  fontSize: 15,
                ),
              ),
              content: devices.isEmpty
                  ? Text(
                      "alerts.no_devices".tr(),
                      style: const TextStyle(fontFamily: 'Mulish', color: AppColors.kgreydark, fontSize: 12),
                    )
                  : SizedBox(
                      width: double.maxFinite,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: devices.length,
                        itemBuilder: (context, index) {
                          final device = devices[index];
                          final isSelected = provider.selectedDeviceIds.contains(device.id);
                          return CheckboxListTile(
                            activeColor: AppColors.kPrimary,
                            checkColor: AppColors.kWhite,
                            title: Text(
                              device.name ?? 'Device ${device.id}',
                              style: const TextStyle(
                                fontFamily: 'Mulish',
                                fontSize: 12,
                                color: AppColors.kBlack,
                              ),
                            ),
                            value: isSelected,
                            onChanged: (val) {
                              if (device.id == null) return;
                              setStateDialog(() {
                                final ids = List<int>.from(provider.selectedDeviceIds);
                                if (val == true) {
                                  ids.add(device.id!);
                                } else {
                                  ids.remove(device.id!);
                                }
                                provider.setDeviceSelection(ids);
                              });
                            },
                          );
                        },
                      ),
                    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    "alerts.done".tr(),
                    style: const TextStyle(
                      color: AppColors.kPrimary,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Mulish',
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDeviceNames = devices
        .where((d) => provider.selectedDeviceIds.contains(d.id))
        .map((d) => d.name ?? 'Device ${d.id}')
        .join(', ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.kBlack.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.kLightGreyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "alerts.devices".tr(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.kPrimary,
              fontFamily: 'Mulish',
            ),
          ),
          const SizedBox(height: 12),
          ZoomTapWidget(
            onTap: () => _showMultiSelectDevicesDialog(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.kGreyFillColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      selectedDeviceNames.isEmpty ? "alerts.select_devices".tr() : selectedDeviceNames,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: selectedDeviceNames.isEmpty ? AppColors.kHintIconColor : AppColors.kBlack,
                        fontFamily: 'Mulish',
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.kgreydark,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
