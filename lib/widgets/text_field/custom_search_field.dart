import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:track_master/constants/app_colors.dart';
import 'package:track_master/utils/size_config.dart';

class CustomSearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final String? filterIcon;
  final Function(String)? onChanged;
  final Function()? onTapFilter;
  final bool withBadge;
  final int filterCount;

  const CustomSearchBarWidget({
    super.key,
    required this.controller,
    this.filterIcon,
    this.hint,
    this.onChanged,
    this.withBadge = false,
    this.filterCount = 0,
    this.onTapFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: SizeConfig.w(4.0),
        vertical: SizeConfig.h(1.5),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 10, top: 15, bottom: 15),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              color: AppColors.kborderGrey,
              size: 12,
            ),
          ),
          hintText: hint ?? "Search",
          fillColor: AppColors.klightGrey,
          hintStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.kborderGrey,
          ),
          filled: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(30.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(30.0),
          ),
        ),
      ),
    );
  }
}
