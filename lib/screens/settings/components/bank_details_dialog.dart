import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/animations/zoom_tap_widget.dart';
import 'package:track_master/utils/size_config.dart';
import 'package:track_master/utils/spacing.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/widgets/button/custom_button.dart';
import 'package:track_master/navigations/nav.dart';
import 'package:track_master/utils/app_snackbar.dart';

class BankDetailsDialog extends StatelessWidget {
  const BankDetailsDialog({super.key});

  static const String accountTitle = "TRACK MASTER";
  static const String bankName = "BANK AL HABIB";
  static const String accountNumber = "1066-0981-027256-01-0";
  static const String iban = "PK23 BAHL 1066 0981 0272 5601";

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    AppSnackbar.success(context, 'bank_dialog.copied'.tr(args: [label]));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.kWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SizeConfig.w(5.0),
            vertical: SizeConfig.h(2.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Dialog Header Icon
              Container(
                height: SizeConfig.s(13.0),
                width: SizeConfig.s(13.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.kPrimary.withValues(alpha: 0.08),
                ),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedBank,
                    color: AppColors.kPrimary,
                    size: 24,
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.h(1.5)),
              CustomTextWidget(
                text: 'bank_dialog.title'.tr(),
                type: TextType.h4,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.kBlack,
                ),
              ),
              SizedBox(height: SizeConfig.h(0.8)),
              CustomTextWidget(
                text: 'bank_dialog.subtitle'.tr(),
                type: TextType.body2,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.kborderGrey,
                ),
              ),
              SizedBox(height: SizeConfig.h(2.0)),

              // Card Layout displaying details
              Container(
                width: double.infinity,
                padding: Spacing.all(4.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E293B), Color(0xFF0F172A)], // Elegant dark Slate theme card
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.kBlack.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bank Name & Icon
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          bankName,
                          style: TextStyle(
                            color: AppColors.kWhite,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Icon(
                          Icons.credit_card_rounded,
                          color: AppColors.kWhite.withValues(alpha: 0.6),
                          size: 24,
                        ),
                      ],
                    ),
                    Spacing.y(2.5),

                    // Account Title Label & Value
                    const Text(
                      "ACCOUNT TITLE",
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      accountTitle,
                      style: TextStyle(
                        color: AppColors.kWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacing.y(2.0),

                    // Account Number Label & Value with Copy Action
                    const Text(
                      "ACCOUNT NUMBER",
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          accountNumber,
                          style: TextStyle(
                            color: AppColors.kWhite,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        ZoomTapWidget(
                          onTap: () => _copyToClipboard(context, accountNumber, "Account Number"),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.kWhite.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.copy_rounded,
                              color: AppColors.kWhite,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Spacing.y(2.0),

                    // IBAN Label & Value with Copy Action
                    const Text(
                      "IBAN",
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            iban,
                            style: TextStyle(
                              color: AppColors.kWhite,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ZoomTapWidget(
                          onTap: () => _copyToClipboard(context, iban.replaceAll(' ', ''), "IBAN"),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.kWhite.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.copy_rounded,
                              color: AppColors.kWhite,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.h(2.5)),

              // Close / Okay Button
              CustomButtonWidget(
                onTap: () {
                  Nav.back();
                },
                type: ButtonType.elevated,
                backgroundColor: AppColors.kPrimary,
                height: 44.0,
                text: CustomTextWidget(
                  text: 'bank_dialog.done'.tr(),
                  type: TextType.body1,
                  style: const TextStyle(
                    color: AppColors.kWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
