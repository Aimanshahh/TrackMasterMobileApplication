import 'package:flutter/material.dart';
import 'package:track_master/widgets/bottom_sheet/components/bottom_sheet_content.dart';
import 'package:track_master/constants/app_colors.dart';

void locationBottomSheet(BuildContext context) {
  showModalBottomSheet(
    backgroundColor: AppColors.kGrayBackground,
    enableDrag: true,
    context: context,
    elevation: 10,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(50),
      ),
    ),
    builder: (BuildContext context) => const LocationSheet(),
  );
}

class LocationSheet extends StatelessWidget {
  const LocationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.kbottomsheet,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(50),
          topRight: Radius.circular(50),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 0,
            offset: Offset(0, -2),
          ),
        ],
      ),
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.78,
      child: const BottomSheetContent(),
    );
  }
}
