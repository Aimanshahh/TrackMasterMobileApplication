import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/alerts_management_provider.dart';

class NotificationChannelsCard extends StatelessWidget {
  final AlertsManagementProvider provider;

  const NotificationChannelsCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final List<String> roboCallTypes = ['32', '33', '34', '35'];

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
            "alerts.notifications".tr(),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.kPrimary,
              fontFamily: 'Mulish',
            ),
          ),
          const SizedBox(height: 12),
          _buildSwitchRow(
            label: "alerts.sound_notification".tr(),
            value: provider.soundNotification,
            onChanged: (val) => provider.toggleSoundState(val),
          ),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          _buildSwitchRow(
            label: "alerts.auto_hide_popup".tr(),
            value: provider.autoHidePopup,
            onChanged: (val) => provider.toggleAutoHideState(val),
          ),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          _buildSwitchRow(
            label: "alerts.push_notification".tr(),
            value: provider.pushNotification,
            onChanged: (val) => provider.togglePushState(val),
          ),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          _buildSwitchRow(
            label: "alerts.email_notification".tr(),
            value: provider.emailNotification,
            onChanged: (val) => provider.toggleEmailState(val),
          ),
          if (provider.emailNotification) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: provider.emailController,
              style: const TextStyle(fontFamily: 'Mulish', fontSize: 13, color: AppColors.kBlack),
              decoration: InputDecoration(
                hintText: "alerts.email_hint".tr(),
                helperText: "ex.: user@example.com;user1@example.com",
                helperStyle: const TextStyle(fontFamily: 'Mulish', fontSize: 11, color: AppColors.kgreydark),
                filled: true,
                fillColor: AppColors.kGreyFillColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.kPrimary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          _buildSwitchRow(
            label: "alerts.webhook_notification".tr(),
            value: provider.webhookNotification,
            onChanged: (val) => provider.toggleWebhookState(val),
          ),
          if (provider.webhookNotification) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: provider.webhookUrlController,
              style: const TextStyle(fontFamily: 'Mulish', fontSize: 13, color: AppColors.kBlack),
              decoration: InputDecoration(
                hintText: "alerts.webhook_hint".tr(),
                helperText: "alerts.webhook_helper".tr(),
                helperStyle: const TextStyle(fontFamily: 'Mulish', fontSize: 11, color: AppColors.kgreydark),
                filled: true,
                fillColor: AppColors.kGreyFillColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.kPrimary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          _buildSwitchRow(
            label: "alerts.robo_call".tr(),
            value: provider.roboCallNotification,
            onChanged: (val) => provider.toggleRoboCallState(val),
          ),
          if (provider.roboCallNotification) ...[
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: provider.selectedRoboCallType,
              style: const TextStyle(fontFamily: 'Mulish', fontSize: 13, color: AppColors.kBlack),
              decoration: InputDecoration(
                labelText: "alerts.robo_call_id".tr(),
                labelStyle: const TextStyle(fontFamily: 'Mulish', fontSize: 13, color: AppColors.kgreydark),
                helperText: "alerts.robo_call_helper".tr(),
                helperStyle: const TextStyle(fontFamily: 'Mulish', fontSize: 10, color: AppColors.kgreydark),
                helperMaxLines: 3,
                filled: true,
                fillColor: AppColors.kGreyFillColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.kPrimary, width: 1.5),
                ),
              ),
              items: roboCallTypes.map((type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text("ID $type", style: const TextStyle(fontFamily: 'Mulish')),
                );
              }).toList(),
              onChanged: (val) => provider.setRoboCallType(val),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.kBlack,
              fontFamily: 'Mulish',
            ),
          ),
          Switch(
            value: value,
            activeColor: AppColors.kWhite,
            activeTrackColor: AppColors.kPrimary,
            inactiveThumbColor: AppColors.kgreydark,
            inactiveTrackColor: AppColors.kGreyFillColor,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
