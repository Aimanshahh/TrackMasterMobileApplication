import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/providers/share_location_provider.dart';
import 'package:track_master/utils/app_snackbar.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';

/// Renders the generated live tracking link with copy actions and direct sharing options.
class LinkDisplayCard extends StatelessWidget {
  const LinkDisplayCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShareLocationProvider>(
      builder: (context, provider, _) {
        final String? url = provider.trackingShareUrl;
        if (url == null || url.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: Spacing.all(3.0),
          decoration: BoxDecoration(
            color: AppColors.kLightGreyBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.kLighterGreyBorderColor,
              width: 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'share_location.share_link_title'.tr(),
                style: TextStyle(
                  fontSize: Spacing.font(1.3),
                  fontWeight: FontWeight.bold,
                  color: AppColors.kSubtitleColor,
                ),
              ),
              Spacing.y(1.0),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: Spacing.hv(3.0, 1.2),
                      decoration: BoxDecoration(
                        color: AppColors.kWhite,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.kLighterGreyBorderColor,
                        ),
                      ),
                      // CHANGE 2: the generated URL is now tappable and
                      // visually styled as a link, instead of plain text.
                      // Uses Material+InkWell (instead of a bare
                      // GestureDetector) so the ENTIRE box is guaranteed
                      // tappable — not just the text glyphs — and so a
                      // visible ripple confirms the tap registered.
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _launchTrackingUrl(context, url),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Text(
                              url,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: Spacing.font(1.3),
                                color: AppColors.kPrimary,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.kPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Spacing.x(1.5),
                  ZoomTapWidget(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: url));
                      AppSnackbar.success(context, 'share_location.link_copied'.tr());
                    },
                    child: Container(
                      padding: Spacing.all(2.5),
                      decoration: BoxDecoration(
                        color: AppColors.kWhite,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.kLighterGreyBorderColor,
                        ),
                      ),
                      child: Icon(
                        Icons.copy_rounded,
                        color: AppColors.kPrimary,
                        size: Spacing.font(2.0),
                      ),
                    ),
                  ),
                ],
              ),
              Spacing.y(2.5),
              Row(
                children: [
                  // WhatsApp direct sharing trigger
                  Expanded(
                    child: ZoomTapWidget(
                      onTap: () => provider.shareWhatsApp(context),
                      child: Container(
                        padding: Spacing.v(1.5),
                        decoration: BoxDecoration(
                          color: AppColors.kWhatsAppGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.kWhatsAppGreen.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              color: AppColors.kWhatsAppGreen,
                              size: Spacing.font(2.0),
                            ),
                            Spacing.x(1.5),
                            Text(
                              'WhatsApp',
                              style: TextStyle(
                                color: AppColors.kWhatsAppGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: Spacing.font(1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Spacing.x(2.0),
                  // System native share trigger
                  Expanded(
                    child: ZoomTapWidget(
                      onTap: () => provider.shareSystem(context),
                      child: Container(
                        padding: Spacing.v(1.5),
                        decoration: BoxDecoration(
                          color: AppColors.kPrimary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.kPrimary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.share_rounded,
                              color: AppColors.kPrimary,
                              size: Spacing.font(2.0),
                            ),
                            Spacing.x(1.5),
                            Text(
                              'share_location.system_share'.tr(),
                              style: TextStyle(
                                color: AppColors.kPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: Spacing.font(1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// NEW: Opens the generated URL externally via the project's existing
/// url_launcher dependency. Tries the standard external-app launch first;
/// if that fails (returns false or throws — covers cases like raw-IP
/// http:// links resolving differently than https:// links on some
/// Android configurations), retries once with the platform's default
/// resolution strategy before falling back to the existing snackbar
/// error system. Never crashes.
Future<void> _launchTrackingUrl(BuildContext context, String url) async {
  final Uri? uri = Uri.tryParse(url);
  if (uri == null) {
    if (context.mounted) {
      AppSnackbar.error(context, 'Could not open the link.');
    }
    return;
  }

  bool launched = false;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }

  if (!launched) {
    try {
      launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      launched = false;
    }
  }

  if (!launched && context.mounted) {
    AppSnackbar.error(context, 'Could not open the link.');
  }
}