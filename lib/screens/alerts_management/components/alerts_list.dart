import 'package:flutter/material.dart';
import 'package:track_master/models/alerts/alert_model.dart';
import 'package:track_master/providers/alerts_management_provider.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/animations/list_fade_slide_animation.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/screens/create_edit_alert/screen.dart';
import 'package:track_master/utils/spacing.dart';

class AlertsList extends StatelessWidget {
  final List<AlertModel> alerts;
  final AlertsManagementProvider provider;
  final Function(int) onDeletePressed;

  const AlertsList({
    super.key,
    required this.alerts,
    required this.provider,
    required this.onDeletePressed,
  });

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          "No alerts configured yet.\nTap '+ Add' to create one.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: Spacing.font(1.6)),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return ListFadeSlideAnimation(
          index: index,
          child: _AlertRuleCard(
            alert: alert,
            provider: provider,
            onDelete: () => onDeletePressed(alert.id ?? 0),
          ),
        );
      },
    );
  }
}

class _AlertRuleCard extends StatelessWidget {
  final AlertModel alert;
  final AlertsManagementProvider provider;
  final VoidCallback onDelete;

  const _AlertRuleCard({
    required this.alert,
    required this.provider,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Determine details for device count
    final int deviceCount = alert.deviceIds.length;
    final String devicesText = deviceCount == 0
        ? "No devices"
        : "$deviceCount device${deviceCount > 1 ? 's' : ''}";

    // Determine details for type icon
    IconData typeIcon = Icons.warning_rounded;
    Color iconBg = AppColors.kgrey;
    if (alert.type == 'overspeed') {
      typeIcon = Icons.speed_rounded;
      iconBg = AppColors.korangelight;
    } else if (alert.type == 'geofence') {
      typeIcon = Icons.map_rounded;
      iconBg = AppColors.skyBlueColor;
    } else if (alert.type == 'offline_duration') {
      typeIcon = Icons.cloud_off_rounded;
      iconBg = AppColors.kborderGrey;
    } else if (alert.type == 'ignition_duration') {
      typeIcon = Icons.vpn_key_rounded;
      iconBg = AppColors.kPrimary;
    }

    // Active channels list
    final List<IconData> channels = [];
    if (alert.pushNotification) channels.add(Icons.notifications_active);
    if (alert.emailNotification) channels.add(Icons.email);
    if (alert.webhookNotification) channels.add(Icons.webhook);
    if (alert.roboCallNotification) channels.add(Icons.phone_in_talk);
    if (alert.soundNotification) channels.add(Icons.volume_up);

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
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(typeIcon, color: AppColors.kWhite, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.name.isEmpty ? "Vehicle Alert" : alert.name,
                      style: const TextStyle(
                        color: AppColors.kBlack,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Mulish',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Type: ${alert.type.replaceAll('_', ' ').toUpperCase()}",
                      style: const TextStyle(
                        color: AppColors.kgreydark,
                        fontSize: 11,
                        fontFamily: 'Mulish',
                      ),
                    ),
                  ],
                ),
              ),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: alert.active,
                  activeColor: AppColors.kWhite,
                  activeTrackColor: AppColors.kPrimary,
                  inactiveThumbColor: AppColors.kWhite,
                  inactiveTrackColor: AppColors.kborderGrey.withOpacity(0.3),
                  onChanged: (value) {
                    provider.toggleAlertActive(alert, value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.desktop_windows_rounded,
                size: 16,
                color: AppColors.kgreydark,
              ),
              const SizedBox(width: 8),
              Text(
                devicesText,
                style: const TextStyle(
                  color: AppColors.kborderGrey,
                  fontSize: 12,
                  fontFamily: 'Mulish',
                ),
              ),
            ],
          ),
          if (channels.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  "Channels: ",
                  style: TextStyle(
                    color: AppColors.kgreydark,
                    fontSize: 11,
                    fontFamily: 'Mulish',
                  ),
                ),
                const SizedBox(width: 4),
                ...channels.map(
                  (icon) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(icon, size: 14, color: AppColors.skyBlueColor),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ZoomTapWidget(
                onTap: () {
                  provider.initEditAlert(alert);
                  Nav.to(CreateEditAlertScreen(alert: alert));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.kGreyFillColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.edit, color: AppColors.skyBlueColor, size: 14),
                      SizedBox(width: 4),
                      Text(
                        "Edit",
                        style: TextStyle(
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.kLightRedBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.delete, color: AppColors.kPrimary, size: 14),
                      SizedBox(width: 4),
                      Text(
                        "Delete",
                        style: TextStyle(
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
