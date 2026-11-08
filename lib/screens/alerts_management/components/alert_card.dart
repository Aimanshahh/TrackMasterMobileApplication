import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/event_model.dart';
import 'package:track_master/models/alerts/alert_model.dart';
import 'package:track_master/providers/alerts_management_provider.dart';
import 'package:track_master/screens/create_edit_alert/screen.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/constants/app_formatter.dart';

class AlertCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onDelete;

  const AlertCard({
    super.key,
    required this.event,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String devicesText =
        event.deviceName == null || event.deviceName!.isEmpty
            ? "alerts_management.no_devices".tr()
            : event.deviceName!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.kgrey,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: AppColors.kWhite,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name == null || event.name!.isEmpty
                          ? "alerts_management.vehicle_alert".tr()
                          : event.name!,
                      style: const TextStyle(
                        color: AppColors.kBlack,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Mulish',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${'alerts_management.type_label'.tr()} ${event.type?.replaceAll('_', ' ').toUpperCase() ?? 'ALERT'}",
                      style: const TextStyle(
                        color: AppColors.kgreydark,
                        fontSize: 11,
                        fontFamily: 'Mulish',
                      ),
                    ),
                  ],
                ),
              ),
              // Switch: Toggles the actual backend alert rule active state
              Consumer<AlertsManagementProvider>(
                builder: (context, alertsMgtProvider, _) {
                  final alertRule = alertsMgtProvider.alerts.firstWhere(
                    (a) => a.id == event.alertId,
                    orElse: () => AlertModel(
                      id: event.alertId,
                      name: event.name ?? 'Alert',
                      active: true,
                      type: 'custom',
                    ),
                  );

                  return Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: alertRule.active,
                      activeThumbColor: AppColors.kWhite,
                      activeTrackColor: AppColors.kPrimary,
                      onChanged: (value) async {
                        if (alertRule.id != null) {
                          final success = await alertsMgtProvider
                              .toggleAlertActive(alertRule, value);
                          if (success && context.mounted) {
                            final status = value
                                ? 'alerts_management.enabled'.tr()
                                : 'alerts_management.disabled'.tr();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'alerts_management.toggle_success'
                                      .tr(args: [alertRule.name, status]),
                                ),
                              ),
                            );
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('alerts_management.not_found'.tr()),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.desktop_windows_rounded,
                  size: 16, color: AppColors.kgreydark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  devicesText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.kborderGrey,
                    fontSize: 12,
                    fontFamily: 'Mulish',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Channel Row: Show standard envelope notification icon as seen in screenshot with message text next to it
          Row(
            children: [
              const Icon(Icons.email, size: 16, color: AppColors.kgreydark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  event.message ?? '',
                  style: const TextStyle(
                    color: AppColors.kborderGrey,
                    fontSize: 12,
                    fontFamily: 'Mulish',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time,
                  size: 14, color: AppColors.kgreydark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "${'alerts_management.created_label'.tr()} ${AppFormatter.formatDeviceTime(event.time ?? event.createdAt)}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.kgreydark,
                    fontSize: 10,
                    fontFamily: 'Mulish',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ZoomTapWidget(
                onTap: () {
                  // Navigate to edit rule configuration if event is linked to an alert rule ID
                  if (event.alertId != null) {
                    final provider = context.read<AlertsManagementProvider>();
                    final alertRule = provider.alerts.firstWhere(
                      (a) => a.id == event.alertId,
                      orElse: () => AlertModel(
                        id: event.alertId,
                        name: event.name ?? 'Alert',
                        type: 'custom',
                      ),
                    );
                    Nav.to(CreateEditAlertScreen(
                        alert: alertRule.id != null ? alertRule : null));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('alerts_management.not_editable'.tr())),
                    );
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.kGreyFillColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.edit,
                          color: AppColors.skyBlueColor, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        "alerts_management.edit".tr(),
                        style: const TextStyle(
                          color: AppColors.skyBlueColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          fontFamily: 'Mulish',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ZoomTapWidget(
                onTap: onDelete,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.kLightRedBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.delete,
                          color: AppColors.kPrimary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        "alerts_management.delete".tr(),
                        style: const TextStyle(
                          color: AppColors.kPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          fontFamily: 'Mulish',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
