import 'package:flutter/material.dart';
import 'package:track_master/constants/app_colors.dart';

class FooterButton extends StatelessWidget {
  final Function() onTap;
  final int? index;
  final String? buttonText;
  final bool isLoading;
  final Color btnColor;
  final Color txtColor;
  final double bottomPadding;
  final double topPadding;
  final bool isDisabled;
  final double? borderRadius;

  const FooterButton({
    super.key,
    required this.onTap,
    this.index,
    this.buttonText,
    this.isLoading = false,
    this.bottomPadding = 0.0,
    this.topPadding = 0.0,
    required this.btnColor,
    required this.txtColor,
    this.isDisabled = false,
    this.borderRadius,
    // kept for backward compat — ignored (no ElevatedButton type)
    @Deprecated('No longer used') dynamic buttonType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: bottomPadding),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: isDisabled ? null : (isLoading ? () {} : onTap),
          style: ElevatedButton.styleFrom(
            backgroundColor: isDisabled ? AppColors.kdisableColor : btnColor,
            disabledBackgroundColor: AppColors.kdisableColor,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 100),
            ),
          ),
          child: isLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: txtColor,
                    strokeWidth: 2.5,
                  ),
                )
              : Text(
                  buttonText ?? '',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDisabled ? AppColors.kdisableTxtColor : txtColor,
                  ),
                ),
        ),
      ),
    );
  }
}
