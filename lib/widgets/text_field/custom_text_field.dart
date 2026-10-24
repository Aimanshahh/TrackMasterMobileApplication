import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:track_master/widgets/text/custom_text.dart';
import 'package:track_master/constants/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController textEditingController;
  final String hintText;
  final String? header;
  final TextStyle? headerStyle;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final TextStyle? hintStyle, style;
  final int? maxLength;
  final bool? autoFocus;
  final double? borderRadius;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final EdgeInsetsGeometry? padding;
  final bool? isObscure;
  final bool? hasSuffix;
  final bool? hasPrefix;
  final Color? filledColor;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? minLines;
  final bool readOnly;
  final bool noBorder;
  final bool showCounter;
  final String? error;
  final Function()? onEditingComplete, onTap;
  final ValueChanged<String>? onChanged;
  final Function(PointerDownEvent)? onTapOutside;

  /// If true, the field masks text and shows an eye-toggle icon automatically.
  final bool obscureText;

  const CustomTextField({
    super.key,
    required this.textEditingController,
    required this.hintText,
    this.obscureText = false,
    this.error,
    this.header,
    this.headerStyle,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.focusNode,
    this.onTap,
    this.style,
    this.borderRadius,
    this.inputFormatters,
    this.padding,
    this.filledColor,
    this.hintStyle,
    this.maxLength,
    this.maxLines,
    this.minLines,
    this.autoFocus = false,
    this.showCounter = false,
    this.validator,
    this.onChanged,
    this.isObscure = true,
    this.readOnly = false,
    this.noBorder = false,
    this.hasSuffix = false,
    this.hasPrefix = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onEditingComplete,
    this.onTapOutside,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  /// Internal obscure state — only used when widget.obscureText is true.
  late bool _isObscure;

  @override
  void initState() {
    super.initState();
    _isObscure = widget.obscureText;
  }

  void _toggleObscure() => setState(() => _isObscure = !_isObscure);

  /// Returns the suffix icon:
  /// - If obscureText is true → built-in eye toggle (always, ignores hasSuffix)
  /// - Else if hasSuffix → caller-provided suffixIcon
  /// - Else → null
  Widget? _buildSuffix() {
    if (widget.obscureText) {
      return GestureDetector(
        onTap: _toggleObscure,
        child: Padding(
          padding: const EdgeInsets.only(left: 8.0, right: 12.0),
          child: HugeIcon(
            icon: _isObscure
                ? HugeIcons.strokeRoundedViewOff
                : HugeIcons.strokeRoundedView,
            color: AppColors.kHintIconColor,
            size: 18,
          ),
        ),
      );
    }
    if (widget.hasSuffix == true && widget.suffixIcon != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 8.0, right: 12.0),
        child: IconTheme(
          data: const IconThemeData(
            color: AppColors.kHintIconColor,
            size: 18,
          ),
          child: widget.suffixIcon!,
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final double radius = widget.borderRadius ?? 12;

    OutlineInputBorder _roundedNoBorder() => OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(radius),
        );

    OutlineInputBorder _roundedBorder(Color color) => OutlineInputBorder(
          borderSide: BorderSide(color: color, width: 2.0),
          borderRadius: BorderRadius.circular(radius),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.header != null) ...[
          CustomTextWidget(
            text: widget.header ?? '',
            style: widget.headerStyle ??
                const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.kgrey,
                ),
          ),
          const SizedBox(height: 4),
        ],
        TextFormField(
          focusNode: widget.focusNode,
          onTap: widget.onTap,
          onTapOutside: widget.onTapOutside,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          textInputAction: widget.textInputAction,
          textAlign: TextAlign.start,
          readOnly: widget.readOnly,
          onChanged: widget.onChanged,
          onEditingComplete: widget.onEditingComplete,
          controller: widget.textEditingController,
          initialValue: null,
          textCapitalization:
              widget.keyboardType != TextInputType.emailAddress ||
                      widget.keyboardType != TextInputType.phone ||
                      widget.keyboardType != TextInputType.number
                  ? TextCapitalization.sentences
                  : TextCapitalization.none,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          autofocus: widget.autoFocus!,
          maxLength: widget.maxLength,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          style: widget.style ??
              const TextStyle(color: AppColors.kBlack, fontSize: 12),
          obscureText: _isObscure,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.filledColor ?? AppColors.kGreyFillColor,
            counterText: widget.showCounter == true ? null : '',
            errorMaxLines: 2,
            contentPadding: widget.padding,
            // ── Borders ──────────────────────────────────────────────────
            enabledBorder: widget.noBorder
                ? _roundedNoBorder()
                : widget.readOnly
                    ? _roundedBorder(AppColors.kgrey)
                    : widget.error != null
                        ? _roundedBorder(AppColors.kerror)
                        : null,
            border: widget.noBorder
                ? _roundedNoBorder()
                : _roundedBorder(AppColors.kgrey),
            focusedBorder: widget.noBorder
                ? _roundedNoBorder()
                : widget.readOnly
                    ? _roundedBorder(AppColors.kgrey)
                    : null,
            errorBorder: _roundedBorder(AppColors.kerror),
            focusedErrorBorder: _roundedBorder(AppColors.kgrey),
            // ── Error ─────────────────────────────────────────────────────
            error: widget.error != null
                ? CustomTextWidget(
                    text: widget.error ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.kerror,
                    ),
                  )
                : null,
            errorStyle: const TextStyle(
              color: AppColors.kerror,
              fontSize: 12.0,
              fontWeight: FontWeight.w400,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 0,
            ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 0,
            ),
            // ── Icons ─────────────────────────────────────────────────────
            suffixIcon: _buildSuffix(),
            prefixIcon: widget.hasPrefix == true && widget.prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 12.0, right: 8.0),
                    child: IconTheme(
                      data: const IconThemeData(
                        color: AppColors.kHintIconColor,
                        size: 18,
                      ),
                      child: widget.prefixIcon!,
                    ),
                  )
                : null,
            // ── Hint ──────────────────────────────────────────────────────
            hintText: widget.hintText,
            hintStyle: widget.hintStyle ??
                const TextStyle(
                  fontSize: 12,
                  color: AppColors.kHintIconColor,
                ),
          ),
          validator: widget.validator,
        ),
      ],
    );
  }
}
