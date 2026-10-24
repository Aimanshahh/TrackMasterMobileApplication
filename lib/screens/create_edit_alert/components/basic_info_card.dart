import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/alerts_management_provider.dart';

class BasicInfoCard extends StatelessWidget {
  final AlertsManagementProvider provider;

  const BasicInfoCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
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
            "alerts.basic_info".tr(),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.kPrimary,
              fontFamily: 'Mulish',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "alerts.alert_name".tr(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
              fontFamily: 'Mulish',
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: provider.nameController,
            style: const TextStyle(
              fontFamily: 'Mulish',
              fontSize: 12,
              color: AppColors.kBlack,
            ),
            decoration: InputDecoration(
              hintText: "alerts.enter_alert_name".tr(),
              hintStyle: const TextStyle(
                color: AppColors.kHintIconColor,
                fontSize: 12,
                fontFamily: 'Mulish',
              ),
              filled: true,
              fillColor: AppColors.kGreyFillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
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
                borderSide: const BorderSide(
                  color: AppColors.kPrimary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "alerts.alert_type".tr(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
              fontFamily: 'Mulish',
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: provider.selectedType,
            dropdownColor: AppColors.kWhite,
            style: const TextStyle(
              fontFamily: 'Mulish',
              fontSize: 12,
              color: AppColors.kBlack,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.kWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.kLighterGreyBorderColor,
                  width: 1.0,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.kLighterGreyBorderColor,
                  width: 1.0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: AppColors.kPrimary,
                  width: 1.5,
                ),
              ),
            ),
            items: provider.alertTypes.map((type) {
              return DropdownMenuItem<String>(
                value: type,
                child: Text(
                  type[0].toUpperCase() +
                      type.substring(1).replaceAll('_', ' '),
                  style: const TextStyle(fontFamily: 'Mulish'),
                ),
              );
            }).toList(),
            onChanged: (val) => provider.setAlertType(val),
          ),
          const SizedBox(height: 16),
          Text(
            "alerts.email_optional".tr(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.kBlack,
              fontFamily: 'Mulish',
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: provider.emailController,
            style: const TextStyle(
              fontFamily: 'Mulish',
              fontSize: 12,
              color: AppColors.kBlack,
            ),
            decoration: InputDecoration(
              hintText: "alerts.enter_email_hint".tr(),
              hintStyle: const TextStyle(
                color: AppColors.kHintIconColor,
                fontSize: 12,
                fontFamily: 'Mulish',
              ),
              filled: true,
              fillColor: AppColors.kGreyFillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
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
                borderSide: const BorderSide(
                  color: AppColors.kPrimary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.kLightGreyBorder),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "alerts.active_status".tr(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                  fontFamily: 'Mulish',
                ),
              ),
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: provider.active,
                  activeColor: AppColors.kWhite,
                  activeTrackColor: AppColors.kPrimary,
                  inactiveThumbColor: AppColors.kgreydark,
                  inactiveTrackColor: AppColors.kGreyFillColor,
                  onChanged: (val) => provider.toggleActiveState(val),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
