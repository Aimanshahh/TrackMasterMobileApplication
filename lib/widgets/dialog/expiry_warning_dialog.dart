import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/models/devices/device_model.dart';
import 'package:track_master/services/renewal_reminder_service.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

class ExpiryWarningDialog extends StatelessWidget {
  final List<DeviceModel> expiringDevices;

  const ExpiryWarningDialog({
    super.key,
    required this.expiringDevices,
  });

  Future<void> _renewViaWhatsApp(BuildContext context,
      {DeviceModel? device}) async {
    final StringBuffer messageBuffer = StringBuffer(
        "Hello TrackMaster Support, I want to renew the following vehicle(s):\n\n");

    final List<DeviceModel> devicesToRenew =
        device == null ? expiringDevices : [device];

    for (final currentDevice in devicesToRenew) {
      final days = currentDevice.remainingDays;
      final plate = (currentDevice.plateNumber != null &&
              currentDevice.plateNumber!.isNotEmpty)
          ? " (${currentDevice.plateNumber})"
          : "";
      if (days != null && days < 0) {
        messageBuffer.writeln(
            "- ${currentDevice.name}$plate: Expired ${days.abs()} day(s) ago");
      } else if (days != null) {
        messageBuffer
            .writeln("- ${currentDevice.name}$plate: Expiring in $days day(s)");
      } else {
        messageBuffer.writeln("- ${currentDevice.name}$plate: Expiring soon");
      }
    }

    final String encodedText = Uri.encodeComponent(messageBuffer.toString());
    final Uri whatsappUrl =
        Uri.parse("https://wa.me/923192803562?text=$encodedText");
    final Uri whatsappAppUrl =
        Uri.parse("whatsapp://send?phone=923192803562&text=$encodedText");

    try {
      if (await canLaunchUrl(whatsappAppUrl)) {
        await launchUrl(whatsappAppUrl);
      } else if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('contact_us.err_whatsapp'.tr())),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('contact_us.err_whatsapp'.tr())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.kWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 8,
      child: Container(
        padding: Spacing.all(5.0),
        constraints: BoxConstraints(
          maxHeight: SizeConfig.h(60.0),
          maxWidth: SizeConfig.w(85.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header icon
            Container(
              width: SizeConfig.w(15.0),
              height: SizeConfig.w(15.0),
              decoration: BoxDecoration(
                color: AppColors.kRed.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hourglass_empty_rounded,
                color: AppColors.kRed,
                size: 32,
              ),
            ),
            Spacing.y(2.0),

            // Title
            Text(
              'expiry_warning.title'.tr(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.kBlack,
              ),
              textAlign: TextAlign.center,
            ),
            Spacing.y(1.0),

            // Description
            Text(
              'expiry_warning.description'.tr(),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.kSubtitleColor,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            Spacing.y(2.0),

            // Expiring devices list
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: expiringDevices.length,
                itemBuilder: (context, index) {
                  final device = expiringDevices[index];
                  final int? days = device.remainingDays;

                  final bool isExpired = days != null && days < 0;
                  final bool isUrgent = days != null && days <= 10;

                  Color badgeColor = AppColors.klightGreenColor;
                  String badgeText = "expiry_warning.expiring_soon".tr();

                  if (isExpired) {
                    badgeColor = AppColors.kRed;
                    badgeText = "expiry_warning.expired".tr();
                  } else if (isUrgent) {
                    badgeColor = AppColors.korangelight;
                    badgeText = "expiry_warning.days_left".tr(args: [days.toString()]);
                  } else if (days != null) {
                    badgeColor = AppColors.korangelight;
                    badgeText = "expiry_warning.days_left".tr(args: [days.toString()]);
                  }

                  return Container(
                    margin: Spacing.only(bottom: 1.5),
                    padding: Spacing.all(3.0),
                    decoration: BoxDecoration(
                      color: AppColors.kLightGreyBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isExpired
                            ? AppColors.kRed.withValues(alpha: 0.2)
                            : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.directions_car_rounded,
                          color: AppColors.kdimblueColor,
                          size: 24,
                        ),
                        Spacing.x(3.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                device.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.kBlack,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (device.plateNumber != null &&
                                  device.plateNumber!.isNotEmpty)
                                Text(
                                  device.plateNumber!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.kborderGrey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                badgeText,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                            Spacing.y(1.0),
                            SizedBox(
                              height: 28,
                              child: TextButton.icon(
                                onPressed: () async {
                                  RenewalReminderService.instance
                                      .stopSpeaking();
                                  Navigator.pop(context);
                                  await _renewViaWhatsApp(context,
                                      device: device);
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                icon:
                                    const Icon(Icons.refresh_rounded, size: 14),
                                label: Text(
                                  'expiry_warning.renew'.tr(),
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Spacing.y(2.0),

            // Actions row
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      RenewalReminderService.instance.stopSpeaking();
                      Navigator.pop(context);
                    },
                    child: Text(
                      "expiry_warning.later".tr(),
                      style: const TextStyle(
                        color: AppColors.kgrey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      RenewalReminderService.instance.stopSpeaking();
                      Navigator.pop(context);
                      await _renewViaWhatsApp(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.kWhatsAppGreen,
                      foregroundColor: AppColors.kWhite,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.chat_rounded, size: 16),
                    label: Text(
                      "expiry_warning.renew_now".tr(),
                      style:
                          const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}